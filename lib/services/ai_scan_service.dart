import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../data/additive_data.dart';
import '../models/scan_result.dart';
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

  /// Cloud deep-check the currently processed text, publishing the result
  /// both as a return value and through [cloudResult] so late subscribers
  /// (already-open screens) get the answer too.
  Future<String?> runCloudDeepCheck(String ingredientsText) async {
    cloudPhase = CloudPhase.waiting;
    cloudError = '';
    cloudExplanation = null;
    final explanation = await cloudDeepCheck(ingredientsText);
    if (explanation == null) {
      cloudPhase = CloudPhase.failed;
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
    final cleaned = _cleanText(rawText);
    final ingredients = _splitIngredients(cleaned);

    var worst = 0; // 0 aman, 1 cek lanjut, 2 berisiko
    final issues = <IngredientIssue>[];
    var known = 0;

    for (final ing in ingredients) {
      final hit = _matchAdditive(ing);
      if (hit == null) continue;
      known++;
      if (hit.kategori == 'berisiko') {
        worst = 2;
        issues.add(IngredientIssue(
          name: ing,
          reason: hit.catatan,
          issueStatus: ScanStatus.berisiko,
        ));
      } else if (hit.kategori == 'syubhat') {
        if (worst < 2) worst = 1;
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

    final confidence = ingredients.isEmpty
        ? 0.30
        : (0.45 + 0.5 * known / ingredients.length).clamp(0.30, 0.95);

    final perluCloud = status != ScanStatus.aman || confidence < 0.70;

    return ScanResult(
      timestamp: DateTime.now(),
      productName: _guessProductName(rawText),
      status: status,
      confidence: confidence,
      issues: issues,
      isOnDevicePath: true,
      cloudDone: false,
      perluCloud: perluCloud,
      rawText: cleaned,
      nutritionLikely: _isNutritionPanel(cleaned),
    );
  }

  /// Cloud deep-check (FR-05) via Firebase AI Logic / Gemini.
  /// Sends ONLY the ingredient text (never photos) to the cloud model.
  /// Returns a plain-language explanation, or null when offline / failed —
  /// the app always stays usable without the cloud path.
  Future<String?> cloudDeepCheck(String ingredientsText) async {
    try {
      if (Firebase.apps.isEmpty) return null;
      // Firebase AI Logic — Gemini via the Google AI backend.
      final ai = FirebaseAI.googleAI();
      final model = ai.generativeModel(
        model: 'gemini-3.5-flash-lite',
        systemInstruction: Content.system(
          'You are a halal ingredient analyst. Given a product ingredient '
          'list, explain in simple English which ingredients are risky, '
          'doubtful (syubhat), or safe for halal consumption and why. '
          'Be concise (max 120 words). Never give a definitive halal or '
          'haram verdict; recommend checking official certification '
          'certification recognised in the user\'s country for certainty.',
        ),
        generationConfig: GenerationConfig(
          temperature: 0.2,
          maxOutputTokens: 300,
        ),
      );
      final response = await model.generateContent([
        Content.text(
          'Analyze this ingredient list for halal concerns:\n\n'
          '$ingredientsText',
        ),
      ]);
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

  String _cleanText(String raw) {
    var t = raw.replaceAll('\r', '');
    t = t.replaceAll(RegExp(r'[^\S\n]+'), ' ');
    return t.trim();
  }

  List<String> _splitIngredients(String text) {
    final normalized = text
        .replaceAll('\n', ',')
        .replaceAll(';', ',')
        .replaceAll(RegExp(r'\b(dan|and)\b', caseSensitive: false), ',');
    return normalized
        .split(',')
        .map((s) => s.trim())
        .map((s) => s.replaceAll(RegExp(r'^[\-\*\d\.\)\s]+'), '').trim())
        .where((s) => s.length >= 2 && s.length <= 60)
        .where((s) => !_isNutritionToken(s))
        .toList();
  }

  Additive? _matchAdditive(String ingredient) {
    final lower = ingredient.toLowerCase();
    for (final a in kAdditives) {
      if (a.kode != '-' && lower.contains(a.kode.toLowerCase())) return a;
      if (lower.contains(a.namaId.toLowerCase())) return a;
      if (lower.contains(a.namaEn.toLowerCase())) return a;
    }
    return null;
  }

  String? _guessProductName(String raw) {
    for (final line in raw.split('\n')) {
      final t = line.trim();
      if (t.length >= 3 && t.length <= 40 && !t.contains(',')) return t;
    }
    return null;
  }

  void dispose() {
    _recognizer.close();
  }
}