import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../data/additive_data.dart';
import '../models/scan_result.dart';
import 'deep_check_prompt.dart';
import 'user_profile.dart';
import 'hybrid_ai_service.dart';

/// Cloud deep-check lifecycle for the current scan.
enum CloudPhase { idle, waiting, done, failed }

/// Layanan analisis AI hybrid (FR-02, FR-04, FR-05).
///
/// Pipeline on-device:
/// 1. ML Kit Text Recognition v2 → teks OCR dari foto.
/// 2. Pemecah bahan + pencocokan [kAdditives] → vonis triase instan.
/// 3. Vonis + keyakinan + penanda perluCloud → [ScanResult].
///
/// Cloud deep-check (FR-05) dipanggil terpisah via [cloudDeepCheck].
class AiScanService {
  AiScanService._();
  static final AiScanService instance = AiScanService._();

  final TextRecognizer _recognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  // ---- live cloud deep-check state ----
  //
  // The cloud answer can land after the user has already opened the result
  // screen (fire-and-forget). ResultScreen, ProcessingScreen and the manual
  // input flow all listen to [cloudState] instead of holding a frozen
  // ScanResult snapshot, so the pending hint always resolves.

  /// Cloud deep-check phase for the current scan.
  CloudPhase cloudPhase = CloudPhase.idle;

  /// Last cloud explanation (null until it lands).
  String? cloudExplanation;

  /// Last cloud failure reason (empty = none yet).
  String cloudError = '';

  /// Live replacement ScanResult; listens update the open result screen.
  final ValueNotifier<ScanResult?> cloudResult = ValueNotifier(null);

  /// Scan id the current deep-check belongs to. Screens use it to decide
  /// whether the global [cloudPhase] describes THEIR scan.
  String? cloudScanId;

  // Ignore late responses from older scans.
  int _cloudRequest = 0;

  int _scanCounter = 0;
  String _nextScanId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${++_scanCounter}';

  /// Cloud deep-check the currently processed text, publishing the result
  /// both as a return value and through [cloudResult] so late subscribers
  /// (already-open screens) get the answer too.
  Future<String?> runCloudDeepCheck(String ingredientsText, {String? scanId}) async {
    final request = ++_cloudRequest;
    cloudScanId = scanId;
    cloudPhase = CloudPhase.waiting;
    cloudError = '';
    cloudExplanation = null;
    final explanation = await cloudDeepCheck(ingredientsText);
    if (request != _cloudRequest) return explanation;
    if (explanation == null) {
      cloudPhase = CloudPhase.failed;
      cloudResult.value = cloudResult.value?.copyWith(
        cloudError: cloudError.isEmpty ? 'cloud_unavailable' : cloudError,
      );
    } else {
      cloudPhase = CloudPhase.done;
      cloudExplanation = explanation;
      cloudResult.value =
          cloudResult.value?.copyWith(cloudExplanation: explanation, cloudDone: true);
    }
    return explanation;
  }

  /// OCR foto komposisi lalu triase on-device.
  Future<ScanResult> scanImagePath(String imagePath) async {
    final input = InputImage.fromFilePath(imagePath);
    final recognized = await _recognizer.processImage(input);
    return scanFromText(recognized.text);
  }

  /// Triase dari teks mentah (hasil OCR atau ketik manual).
  ScanResult scanFromText(String rawText) {
    final scanId = _nextScanId();
    final cleaned = _cleanText(rawText);
    final range = _compositionRange(cleaned);
    final scope = range ?? cleaned;
    final ingredients = _splitIngredients(scope);

    // OCR mangles E-numbers; recover them from the raw text and add the
    // recovered codes as their own tokens so the DB lookup sees them.
    final eCodes = _extractENumbers(scope);
    final merged = <String>[...ingredients];
    final seenE = <String>{};
    for (final code in eCodes) {
      if (seenE.add(code) && !merged.any((m) => m.toUpperCase() == code)) {
        merged.add(code);
      }
    }

    // Guard: a capture without a readable ingredient list must NOT produce
    // a verdict. Answering SAFE for a failed read hides real haram
    // ingredients (a photo that caught only the nutrition panel).
    final outcome = _assessOutcome(rawText, scope, merged);
    if (outcome != ScanOutcome.ok) {
      return ScanResult(
        timestamp: DateTime.now(),
        scanId: scanId,
        productName: _guessProductName(cleaned),
        status: ScanStatus.aman,
        confidence: 0.0,
        issues: const [],
        isOnDevicePath: true,
        cloudDone: false,
        perluCloud: false,
        rawText: cleaned,
        ingredients: const [],
        outcome: outcome,
        country: UserProfile.instance.country,
      );
    }

    var worst = 0; // 0 aman, 1 cek lanjut, 2 berisiko
    final issues = <IngredientIssue>[];
    var known = 0;
    final seenFlag = <String>{};

    for (final ing in merged) {
      final hit = _matchAdditive(ing);
      if (hit == null) continue;
      known++;
      // Dedupe: a bare "E120" and "Pewarna Karmin (E120)" are the same
      // additive and must produce ONE flag, not two cards.
      final key = _flagKey(ing, hit);
      if (!seenFlag.add(key)) continue;
      if (hit.kategori == 'berisiko') {
        worst = 2;
        issues.add(IngredientIssue(
          name: ing,
          reason: hit.catatan,
          issueStatus: ScanStatus.berisiko,
        ));
      } else if (hit.kategori == 'syubhat') {
        if (worst < 1) worst = 1;
        issues.add(IngredientIssue(
          name: ing,
          reason: hit.catatan,
          issueStatus: ScanStatus.cekLanjut,
        ));
      }
    }

    // Unknown ingredients only lower confidence (pushes cloud deep-check);
    // they never raise the verdict to CHECK on their own — CHECK requires
    // at least one flagged ingredient (no "CHECK — 0 ingredients").

    final status = worst == 2
        ? ScanStatus.berisiko
        : worst == 1
            ? ScanStatus.cekLanjut
            : ScanStatus.aman;

    final confidence = merged.isEmpty
        ? 0.30
        : (0.45 + 0.5 * known / merged.length).clamp(0.30, 0.95);

    final perluCloud = outcome == ScanOutcome.ok;

    return ScanResult(
      timestamp: DateTime.now(),
      scanId: scanId,
      productName: _guessProductName(cleaned),
      status: status,
      confidence: confidence,
      issues: issues,
      isOnDevicePath: true,
      cloudDone: false,
      perluCloud: perluCloud,
      rawText: cleaned,
      ingredients: merged,
      outcome: ScanOutcome.ok,
      nutritionLikely: _isNutritionPanel(cleaned),
      country: UserProfile.instance.country,
    );
  }

  /// Cloud deep-check (FR-05) via Firebase AI Logic / Gemini.
  /// Sends ONLY the ingredient text (never photos) to the cloud model.
  /// Returns a plain-language explanation, or null when offline / failed —
  /// the app always stays usable without the cloud path.
  Future<String?> cloudDeepCheck(String ingredientsText) async {
    try {
      if (Firebase.apps.isEmpty) {
        // Without this the UI kept showing the pending spinner forever: the
        // deep-check was "done" (null) but no failure reason existed.
        cloudError = 'firebase_unavailable';
        return null;
      }
      // Firebase AI Logic — Gemini via the Google AI backend.
      final ai = FirebaseAI.googleAI();
      final model = ai.generativeModel(
        model: 'gemini-3.5-flash-lite',
        systemInstruction: Content.system(kDeepCheckSystemPrompt),
        generationConfig: GenerationConfig(
          temperature: 0.2,
          maxOutputTokens: 450,
        ),
      );
      final response = await model.generateContent([
        Content.text(
          'Product label text captured from the device:\n\n'
          '$ingredientsText',
        ),
      ]).timeout(const Duration(seconds: 15));
      return response.text;
    } catch (e) {
      cloudError = e.toString();
      debugPrint('cloudDeepCheck error: $e');
      return null;
    }
  }

  /// On-device Nano triage reasoning (FR-04) via the native hybrid AI bridge.
  /// Input: OCR text + local DB findings. Output: structured verdict
  /// suggestion, or null when Nano is unavailable (DB verdict stands).
  Future<String?> nanoTriage(String ingredientsText, String dbFindings) =>
      HybridAiService.instance
          .triageReasoning(
            ingredientsText: ingredientsText,
            localDbFindings: dbFindings,
          )
          .then((text) {
            if (text != null) {
              lastInferenceSource =
                  HybridAiService.instance.lastInferenceSource;
            }
            return text;
          });

  /// inferenceSource of the last Nano/hybrid response
  /// (ON_DEVICE / IN_CLOUD / FALLBACK / UNKNOWN) — runtime proof badge.
  String lastInferenceSource = 'UNKNOWN';


  /// Back-compat alias for the last cloud failure reason.
  String get lastCloudError => cloudError;

  // ---- helpers ----

  static final RegExp _nutritionRe = RegExp(
    r'(takaran saji|sajian per kemasan|serving size|servings? per|'
    r'energi total|total energy|calories|kalori|kkal|kcal|'
    r'lemak total|total fat|lemak jenuh|saturated fat|trans fat|'
    r'kolesterol|cholesterol|natrium|sodium|karbohidrat|carbohydrate|'
    r'serat pangan|dietary fiber|gula total|total sugars?|protein|'
    r'%\s*akg|akg|daily value|vitamin [a-z0-9]+|kalsium|calcium|zat besi|iron|'
    r'informasi nilai gizi|nutrition (facts|information))',
    caseSensitive: false,
  );

  /// Nutrition-panel prose that survives the anchor cut because OCR
  /// interleaves the panel with the ingredient list on real packs.
  /// Line-level markers only — bare words like "salt" or "sugar" are also
  /// legitimate ingredients, so they must never drop a whole line.
  static final RegExp _panelLineRe = RegExp(
    r'(tells? (you )?how|nutrient|serving of food|nutrition advice|'
    r'contribute to a? ?diet|daily value|%\s?dv|'
    r'energi dari lemak|energy from fat|jumlah per|amount per serving|'
    r'lebih tinggi atau lebih|mungkin lebih|energ!|'
    r'berdasarkan kebutuhan|used for general)',
    caseSensitive: false,
  );

  /// Token-level panel debris. The trailing slash marks a nutrition-table
  /// row ("Gula/", "Salt/", "Lemak/") and cannot appear in an ingredient.
  static final RegExp _panelTokenRe = RegExp(
    r'(gula/|sugar/|garam/|salt/|lemak/|fat/|'
    r'dietary fiber|diet|sajian|serving|'
    r'^\d+\s?%\s?dv)',
    caseSensitive: false,
  );

  /// True when the OCR text is dominated by a nutrition-facts panel rather
  /// than an ingredient list.
  bool _isNutritionPanel(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) return false;
    final hits = lines.where((l) => _nutritionRe.hasMatch(l)).length;
    final hasIngredientHeader = RegExp(r'(komposisi|ingredients?|bahan)\s*:',
            caseSensitive: false)
        .hasMatch(text);
    return !hasIngredientHeader && hits >= 3 && hits / lines.length >= 0.3;
  }

  /// Drop nutrition-panel tokens so they are never counted as ingredients.
  bool _isNutritionToken(String s) =>
      _nutritionRe.hasMatch(s) || RegExp(r'^[\d\s.,%]+(g|mg|kkal|kcal|%)?$',
          caseSensitive: false).hasMatch(s);

  /// Finds COMPONENT/INGREDIENTS header and the end of the list (allergen
  /// line, storage line, nutrition anchor, footer). Returns only the range
  /// that is allowed to produce flags and counts, or null when there is no
  /// header at all.
  static final RegExp _anchorRe = RegExp(
    r'(komposisi|ingredients?|bahan[- ]limit|daftar bahan|'
    r'composition|contains|net wt|berat bersih)',
    caseSensitive: false,
  );

  static final RegExp _endRe = RegExp(
    r'(mengandung alergen|contain allergen|may contain|mengandung|'
    r'simpan di tempat|store in|nutrition|informasi nilai|'
    r'takaran saji|serving size|produsen|diproduksi oleh|'
    r'distributor|importir|halal mui|badan pom|bpom|'
    r'cooking instruction|cara penyajian|cara penyimpanan|'
    r'best before|kedaluwarsa|exp(iry)? date|abn|barcode)',
    caseSensitive: false,
  );

  String? _compositionRange(String text) {
    final lower = text.toLowerCase();
    final m = _anchorRe.firstMatch(lower);
    if (m == null) return null;
    final end = _endIndex(lower, m.start);
    final slice = text.substring(m.start, end).trim();
    return slice.length > 20 ? slice : null;
  }

  /// Index just past the composition list, searching from [from].
  int _endIndex(String lower, int from) {
    final tail = lower.substring(from);
    final e = _endRe.firstMatch(tail);
    if (e == null || e.start == 0) return lower.length;
    return from + e.start;
  }

  /// Decides whether the capture contains a readable ingredient list at all.
  /// [scope] is the composition range (or the whole cleaned text when there
  /// is no header); [tokens] the parsed ingredient list. The ratio uses
  /// [rawText]: a panel-only capture is stripped to empty by the nutrition
  /// cut, so the cleaned string can no longer tell us anything.
  ScanOutcome _assessOutcome(
      String rawText, String scope, List<String> tokens) {
    final source = rawText.trim();
    final lettersOnly = source.replaceAll(RegExp(r'[^A-Za-z ]'), '').length;
    final ratio = source.isEmpty ? 0.0 : lettersOnly / source.length;
    final hasAnchor = _anchorRe.hasMatch(source);
    // Panel-only captures are the common field failure: report "no ingredient
    // list" (actionable: point at the ingredients panel) rather than
    // "unreadable", even though a panel is digit-heavy.
    if (!hasAnchor && _nutritionRe.hasMatch(source) && tokens.length < 5) {
      return ScanOutcome.noIngredientList;
    }
    if (ratio < 0.35 && tokens.length < 3) return ScanOutcome.unreadable;
    if (!hasAnchor && tokens.length < 3) return ScanOutcome.noIngredientList;
    return ScanOutcome.ok;
  }

  String _cleanText(String raw) {
    var t = raw.replaceAll('\r', '');
    t = t.replaceAll(RegExp(r'[^\S\n]+'), ' ');
    t = _stripUiChrome(t);
    t = _stripNutritionPanel(t);
    return t.trim();
  }

  /// Phone/app chrome that OCR picks up around the label: status bar,
  /// result-screen headers, verdict badges. The first OCR line of a scan
  /// is very often the phone's status bar, and [guessProductName] used to
  /// pick it as the product name.
  static final RegExp _chromeRe = RegExp(
    r'(^|\n)\s*'
    r'(\d{1,2}[:.]\d{2}\s' // 14:39 or 14.39 + trailing icons garbage
    r'|[<\[]?\s*Analysis Result'
    r'|^(SAFE|RISKY|CHECK)$'
    r'|No risky ingredients detected'
    r'|\d+ ingredients? (need|found)'
    r'|Ingredients checked'
    r'|You.?re offline.*'
    r'|Composition$'
    r'|Look for the official halal mark.*'
    r'|Y\s?i$)',
    caseSensitive: false,
    multiLine: true,
  );

  String _stripUiChrome(String t) =>
      t.split('\n').where((l) => !_chromeRe.hasMatch(l)).join('\n');

  /// Everything from the first nutrition-panel anchor down is panel, not
  /// ingredients. Anchors cover both Indonesian and English labels.
  static final RegExp _nutritionAnchorRe = RegExp(
    r'(informasi nilai gizi|nutrition facts?|nutrition information|'
    r'takaran saji|serving size|sajian per kemasan|servings? per (pack|container))',
    caseSensitive: false,
  );

  static final RegExp _akgLineRe = RegExp(
    r'(persen akg|kebutuhan energi|daily value|% dv)',
    caseSensitive: false,
  );

  String _stripNutritionPanel(String t) {
    final lines = t.split('\n');
    final cut = lines.indexWhere(_nutritionAnchorRe.hasMatch);
    final kept = cut >= 0 ? lines.sublist(0, cut) : lines;
    return kept
        .where((l) => !_akgLineRe.hasMatch(l))
        .where((l) => !_panelLineRe.hasMatch(l))
        .join('\n');
  }

  /// Junk ingredient tokens: pure numbers/percentages/units/punctuation,
  /// fragments shorter than 3 letters (unless they are an E-number), and
  /// tokens that carry no letters at all.
  static final RegExp _junkTokenRe = RegExp(
      r'^[\d\s.,%()\-+/]*$|^(g|mg|ml|kkal|kcal|gr|kg|oz|fl|oz)$',
      caseSensitive: false);
  static final RegExp _eNumberRe = RegExp(r'^E\s?\d{3,4}[a-z]?$', caseSensitive: false);

  bool _isJunkToken(String s) {
    if (s.length < 3) return true;
    if (_junkTokenRe.hasMatch(s)) return true;
    if (_eNumberRe.hasMatch(s)) return false; // E-numbers are always kept
    if (_panelTokenRe.hasMatch(s)) return true;
    final letters = s.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return letters.length < 3;
  }

  List<String> _splitIngredients(String text) {
    // Join hyphenated line breaks first: "Pengemulsi Mono-\ndan Digliserida"
    // must become one ingredient, not a ghost "Pengemulsi Mono-" token.
    final joined =
        text.replaceAll(RegExp(r'(\w)-\s*\n\s*(\w)'), '\$1-\$2');
    final normalized = joined
        .replaceAll('\n', ',')
        .replaceAll(';', ',')
        .replaceAll(RegExp(r'\b(dan|and)\b', caseSensitive: false), ',');
    final tokens = normalized
        .split(',')
        .map((s) => s.trim())
        .map((s) => s.replaceAll(RegExp(r'^[\-\*\d\.\)\s]+'), '').trim())
        .where((s) => s.isNotEmpty)
        // A token that still ends with "-" is a split fragment, never an
        // ingredient of its own.
        .where((s) => !s.endsWith('-'))
        .where((s) => !_isJunkToken(s))
        .where((s) => !_isNutritionToken(s))
        .toList();
    // De-dup, keep order.
    final seen = <String>{};
    return tokens.where(seen.add).toList();
  }

  /// OCR mangles E-numbers (`[E6ZI`, `IE960)`, `ESO9il`). Extract every
  /// candidate, normalise only inside the candidate (Z->2, O->0, I->1),
  /// and return the cleaned codes. These join the ingredient list so the
  /// DB lookup actually sees E631 / E627 / E960.
  /// OCR mangles E-numbers (`[E6ZI`, `IE960)`, `ESO9il`). Two sources, in
  /// order of reliability:
  ///  1. chemical NAMES next to a code (Disodium inosinate → E631 etc.),
  ///     which survive OCR far better than the digits;
  ///  2. tolerant digit extraction with in-candidate normalisation only.
  static const Map<String, String> _nameToCode = {
    'monosodium glutamate': 'E621',
    'mononatrium glutamat': 'E621',
    'disodium inosinate': 'E631',
    'dinatrium inosinat': 'E631',
    'disodium guanylate': 'E627',
    'dinatrium guanilat': 'E627',
    'guanilat': 'E627',
    'inosinate': 'E631',
    'steviol': 'E960',
    'glikosida steviol': 'E960',
    'ammonium carbonate': 'E503',
    'amonium karbonat': 'E503',
    'sodium benzoate': 'E211',
    'natrium benzoat': 'E211',
    'potassium sorbate': 'E202',
    'kalium sorbat': 'E202',
  };

  List<String> _extractENumbers(String text) {
    final codes = <String>[];
    final seen = <String>{};
    final lower = text.toLowerCase();

    // 1. Chemical-name route.
    _nameToCode.forEach((name, code) {
      if (lower.contains(name) && seen.add(code)) codes.add(code);
    });

    // 2. Digit route. Candidate = optional confusable prefix + E + 2-4
    //    digits with OCR confusables allowed inside.
    final re = RegExp(r'([IZO1Ee]?\s?E\s?[Z0O1I6]?\s?\d{2,4}[a-z]?)');
    for (final m in re.allMatches(text)) {
      var cand = m.group(1)!.toUpperCase().replaceAll(RegExp(r'\s'), '');
      if (cand.startsWith('I') || cand.startsWith('1')) {
        cand = cand.substring(1);
      }
      cand = cand.replaceAll('Z', '2').replaceAll('O', '0').replaceAll('I', '1');
      if (!RegExp(r'^E\d{3,4}$').hasMatch(cand)) continue;
      if (seen.add(cand)) codes.add(cand);
    }
    return codes;
  }

  Additive? _matchAdditive(String ingredient) {
    final lower = ingredient.toLowerCase();
    for (final a in kAdditives) {
      if (a.kode != '-' && _containsTerm(lower, a.kode.toLowerCase())) return a;
      if (_containsTerm(lower, a.namaId.toLowerCase())) return a;
      if (_containsTerm(lower, a.namaEn.toLowerCase())) return a;
    }
    return null;
  }

  /// Identity of a flag for dedupe purposes: the additive code when the DB
  /// entry has one, otherwise the normalised DB name. A bare "E120" and
  /// "Pewarna Karmin (E120)" collapse to the same key.
  String _flagKey(String ingredient, Additive hit) {
    if (hit.kode != '-') return hit.kode.toUpperCase();
    return hit.namaEn.toLowerCase();
  }

  /// Word-boundary match. A plain `contains` made "Breadcrumb" match "Rum"
  /// (a risky alcohol additive) — "crumb" contains "rum". Multi-word terms
  /// ("mono and diglycerides") need a looser boundary, and short codes must
  /// still match inside a longer token ("E471" inside "(E471)").
  bool _containsTerm(String haystack, String term) {
    if (term.isEmpty) return false;
    if (term.length <= 4) {
      // Short names like "Rum", "Ham", "E471": require a word boundary.
      final re = RegExp(
        '(?<![a-z0-9])${RegExp.escape(term)}(?![a-z0-9])',
      );
      return re.hasMatch(haystack);
    }
    // Long names: substring is fine, but never across a token break that
    // would join two different words (e.g. "salt" in "salt&vinegar").
    return haystack.contains(term);
  }

  /// Lines that describe allergen warnings must never become the product
  /// title: the old implementation picked the first short line without a
  /// comma, which on real scans is either the phone status bar or an
  /// allergen fragment like "and milk".
  static final RegExp _badTitleRe = RegExp(
      r'contain|mengandung|alergen|allergen|may contain|dapat mengandung|'
      r'etc\.|nothing suspicious|ingredients|komposisi|composition|'
      r'nutrition|informasi nilai|scanned|analysis result|'
      r'^\W',
      caseSensitive: false);

  /// Brand-only lines are not product names: every controlled render sample
  /// came out titled with the brand ("TdsignCo").
  static final RegExp _brandOnlyRe = RegExp(
    r'^([A-Za-z][A-Za-z0-9]{2,12}(co|corp|ltd|inc|group|gmbh|pty|foods?|snacks?)\.?)$',
    caseSensitive: false,
  );

  /// A clean product name: starts with a letter, letters/digits/spaces only,
  /// at least three letters, no OCR punctuation debris.
  static final RegExp _cleanTitleRe = RegExp(r'^[A-Za-z][A-Za-z0-9 .&\-]{2,39}$');

  // ---- "there is no product name in this frame" (N2) ----
  //
  // A composition-only capture is a first-class flow: the app itself tells
  // the user to scan the ingredients panel, and that panel normally carries no
  // product name. Falling back to the top OCR line then titles the scan with
  // panel headers ("Serving size"), sentence fragments, or capitalised
  // ingredient names. These three tests reject such candidates; the caller
  // then renders "Unnamed scan" instead of an OCR fragment.

  /// Header phrases that are never a product name.
  static final RegExp _nonNameHeaderRe = RegExp(
    r'\b(serving size|servings? per|sajian per|takaran saji|'
    r'nutrition|informasi nilai gizi|nilai gizi|amount per|'
    r'about\b|per serving|daily value|% ?dv|ingredients?|komposisi|'
    r'composition|bahan baku|allergen|alergen)\b',
    caseSensitive: false,
  );

  /// Chemical / additive vocabulary that marks a line as an ingredient, not a
  /// product name (e.g. "TICALCUM PHOSPHATE").
  static const List<String> _chemicalWords = [
    'phosphate', 'phosphat', 'sodium', 'natrium', 'potassium', 'kalium',
    'calcium', 'kalsium', 'magnesium', 'acid', 'asam', 'chloride', 'klorida',
    'carbonate', 'karbonat', 'dioxide', 'dioksida', 'sulfate', 'sulphate',
    'nitrate', 'nitrit', 'glutamate', 'glutamat', 'inosinate', 'inosinat',
    'guanylate', 'guanylat', 'lecithin', 'lesitin', 'xanthan', 'cellulose',
    'selulosa', 'starch', 'pati', 'maltodextrin', 'dextrose', 'fructose',
    'glucose', 'sucrose', 'sucralose', 'aspartame', 'benzoate', 'propionate',
    'sorbate', 'citric', 'lactic', 'ascorbic', 'tocopherol', 'carmine',
    'karmin', 'gelatin', 'casein', 'whey', 'lactose', 'gluten', 'colorant',
    'pewarna', 'pengemulsi', 'pemanis', 'pengawet', 'monosodium', 'disodium',
    'tricalcium', 'silicon', 'talcum',
  ];

  /// Words that are only ever junk in a title slot.
  static const List<String> _stopTitleWords = [
    'other', 'others', 'serving', 'size', 'amount', 'total', 'about',
    'nutrition', 'ingredients', 'ingredient', 'komposisi', 'composition',
    'bahan', 'sajian', 'takaran', 'product', 'produk', 'label', 'scan',
  ];

  bool _isNonNameTitle(String t) {
    final lower = t.toLowerCase();
    if (_nonNameHeaderRe.hasMatch(t)) return true;
    // E-numbers anywhere in the line mean it is an additive entry.
    if (RegExp(r'\bE\s?\d{3,4}[a-z]?\b', caseSensitive: false).hasMatch(t)) {
      return true;
    }
    for (final w in _chemicalWords) {
      if (RegExp(r'\b' + RegExp.escape(w) + r'\b', caseSensitive: false)
          .hasMatch(lower)) {
        return true;
      }
    }
    // Known additive in the local DB → ingredient line, not a product.
    if (_matchAdditive(t) != null) return true;
    // A line made only of junk words ("OTHER", "Serving size").
    final words = lower
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.length >= 2)
        .toList();
    if (words.isNotEmpty && words.every(_stopTitleWords.contains)) return true;
    return _looksLikeJunkCaps(t);
  }

  /// All-caps OCR debris ("AOIER OTHER") is not a product name. Genuine
  /// all-caps brands stay: they read like a word (vowel balance, no 4-letter
  /// consonant run, no 3-vowel run).
  bool _looksLikeJunkCaps(String t) {
    final letters = t.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (letters.length < 4) return true;
    if (letters != letters.toUpperCase()) return false;
    final vowels = RegExp('[AEIOU]').allMatches(letters).length;
    final ratio = vowels / letters.length;
    if (ratio < 0.18 || ratio > 0.65) return true;
    if (RegExp(r'[AEIOU]{3,}').hasMatch(letters)) return true;
    if (RegExp(r'[B-DF-HJ-NP-TV-Z]{4,}').hasMatch(letters)) return true;
    return false;
  }

  String? _guessProductName(String raw) {
    for (final line in raw.split('\n')) {
      final t = line.trim();
      if (t.length < 3 || t.length > 40) continue;
      if (t.contains(',')) continue;
      if (!_cleanTitleRe.hasMatch(t)) continue;
      if (_badTitleRe.hasMatch(t)) continue;
      if (_brandOnlyRe.hasMatch(t)) continue;
      if (_chromeRe.hasMatch(t)) continue;
      if (t.replaceAll(RegExp(r'[^a-zA-Z]'), '').length < 3) continue;
      // Reject all-lowercase OCR debris ("y and milk", "seeingredin").
      if (t[0] != t[0].toUpperCase() || t[0] == t[0].toLowerCase()) continue;
      // A composition-only capture has no name in frame — say so instead of
      // promoting a panel header or an ingredient line to the title.
      if (_isNonNameTitle(t)) continue;
      return t;
    }
    return null;
  }

  void dispose() {
    _recognizer.close();
  }
}