import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bahasa aplikasi. ID = Indonesia (default), EN = English.
/// Hackathon butuh minimal dukungan English — toggle ada di Pengaturan.
enum AppLang { id, en }

extension AppLangX on AppLang {
  String get code => this == AppLang.id ? 'id' : 'en';
  String get label => this == AppLang.id ? 'Bahasa Indonesia' : 'English';
  String get flag => this == AppLang.id ? '🇮🇩' : '🇬🇧';
  Locale get locale => this == AppLang.id ? const Locale('id') : const Locale('en');
}

/// State bahasa global. Notify listener supaya widget yang perlu rebuild
/// (AppShell) ikut berubah saat user toggle di Pengaturan.
class L10n extends ChangeNotifier {
  static final L10n instance = L10n._();
  L10n._();

  static const _prefsKey = 'app_lang';

  AppLang _lang = AppLang.id;
  AppLang get lang => _lang;
  bool get isEn => _lang == AppLang.en;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKey);
    if (saved == 'en' || saved == 'id') {
      _lang = AppLang.values.firstWhere((l) => l.code == saved);
      notifyListeners();
    }
  }

  Future<void> setLang(AppLang l) async {
    if (_lang == l) return;
    _lang = l;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, l.code);
  }

  Future<void> toggle() => setLang(isEn ? AppLang.id : AppLang.en);
}

/// Akses string global: `t('nav.home')`, `t.f('home.greeting', {'name': 'Rina'})`.
class T {
  T._();
  static final T instance = T._();

  Map<String, String> _active = _stringsId;

  bool get isEn => L10n.instance.isEn;

  /// Dipanggil saat L10n notify — swap map aktif.
  void refresh() {
    _active = L10n.instance.isEn ? _stringsEn : _stringsId;
  }

  String call(String key) => _active[key] ?? key;

  /// Interpolasi: `t.f('a.b', {'n': '3'})`.
  String f(String key, Map<String, String> vars) {
    var s = call(key);
    vars.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }
}

/// Shorthand global: `t('nav.home')`.
final t = T.instance;

// ── Indonesia ──────────────────────────────────────────────────────────
const Map<String, String> _stringsId = {
  // nav
  'nav.home': 'Beranda',
  'nav.scan': 'Pindai',
  'nav.history': 'Riwayat',
  'nav.scanSemantic': 'Pindai komposisi',
  // home
  'home.greeting': 'Assalamu’alaikum, {name} 👋',
  'home.greetingAnon': 'Assalamu’alaikum 👋',
  'home.headline': 'Pindai label komposisi,\nrisiko halal dalam hitungan detik.',
  'home.cta': 'PINDAI',
  'home.ctaSub': 'Ketuk untuk memindai komposisi',
  'home.statScanned': 'Produk dipindai',
  'home.statReview': 'Perlu dicek',
  'home.recent': 'Pindaian terakhir',
  'home.viewAll': 'Lihat semua',
  'home.emptyTitle': 'Belum ada riwayat',
  'home.emptySub': 'Mulai dengan tombol PINDAI di atas.',
  'home.disclaimer':
      'HalalScan adalah alat skrining awal, bukan penentu status halal. '
      'Cek sertifikasi resmi BPJPH untuk kepastian.',
  // edu card
  'home.eduTitle': 'Bahan yang perlu diwaspadai',
  'home.eduSub': 'Bahan yang sering perlu dicek',
  'home.eduSeeAll': 'Pelajari lebih lanjut',
  // settings
  'settings.title': 'Pengaturan',
  'settings.langSection': 'Bahasa',
  'settings.langDesc':
      'English wajib didukung untuk juri internasional & rekaman demo.',
  'settings.nameSection': 'Nama Sapaan',
  'settings.nameHint': 'mis. Rina',
  'settings.nameDesc':
      'Muncul di sapaan Beranda. Kosongkan untuk sapaan tanpa nama.',
  'settings.aiSection': 'Jalur AI',
  'settings.onDevice': '🟢 On-device',
  'settings.onDeviceBadge': 'SIAP · OFFLINE',
  'settings.onDeviceSub': 'OCR + database aditif lokal (200+ entri).',
  'settings.deepCheck': '☁️ Deep-check',
  'settings.deepCheckBadge': 'MENUNGGU INTERNET',
  'settings.deepCheckSub': 'Gemini Cloud — aktif saat Firebase AI Logic terhubung.',
  'settings.privacySection': 'Privasi',
  'settings.privacy':
      'Riwayat scan disimpan lokal di perangkat (SharedPreferences). '
      'Tidak ada foto yang dikirim ke server. Saat deep-check cloud aktif, '
      'hanya teks daftar bahan yang dikirim.',
  'settings.aboutSection': 'Tentang',
  'settings.about':
      'Skrining awal berbasis AI on-device. Bukan penentu status halal. '
      'Selalu periksa logo sertifikasi resmi BPJPH pada kemasan.',
  // history
  'history.title': 'Riwayat',
  'history.searchHint': 'Cari produk...',
  'history.filterAll': 'Semua',
  'history.filterSafe': 'Aman',
  'history.filterCheck': 'Cek Lanjut',
  'history.filterRisky': 'Berisiko',
  'history.emptyTitle': 'Belum ada riwayat',
  'history.emptySub': 'Produk yang kamu pindai akan muncul di sini.',
  'history.deleted': 'Riwayat dihapus',
  'history.today': 'HARI INI',
  'history.week': 'MINGGU INI',
  'history.older': 'LEBIH LAMA',
  'history.yesterday': 'Kemarin, {t}',
  // camera
  'camera.title': 'Pindai Komposisi',
  'camera.onDevice': '⚡ On-device',
  'camera.frameHint': 'Posisikan daftar komposisi di dalam bingkai',
  'camera.flashOn': 'Flash aktif',
  'camera.flashOff': 'Flash mati',
  'camera.gallery': 'Galeri',
  'camera.manual': 'Ketik',
  'camera.error': 'Gagal membuka kamera: {e}',
  // manual input
  'manual.title': 'Ketik Komposisi',
  'manual.hint': 'Salin daftar bahan dari kemasan',
  'manual.placeholder':
      'Contoh:\nTepung terigu, gula, minyak nabati, gelatin, lesitin kedelai (E322), perisa artisinal...',
  'manual.analyze': 'Analisis',
  'manual.analyzing': 'Menganalisis...',
  'manual.empty': 'Tulis dulu daftar komposisinya.',
  // processing
  'proc.title': 'Menganalisis…',
  'proc.airplane': '✈ Mode pesawat',
  'proc.step1': 'Membaca daftar bahan',
  'proc.step1Sub': '{n} bahan terbaca dari foto, langsung di perangkat',
  'proc.step2': 'Triase on-device',
  'proc.step2Sub': 'dicocokkan dengan 200+ database aditif lokal',
  'proc.step3': 'Deep-check cloud — menunggu',
  'proc.step3Sub':
      '{n} bahan ambigu (E471). Hasil awal sudah bisa dibuka; '
      'deep-check jalan otomatis saat internet kembali',
  'proc.viewResult': 'LIHAT HASIL AWAL →',
  'proc.disclaimer':
      'User tidak pernah terkunci di layar ini. Vonis awal target < 2 detik.',
  'proc.error': 'Gagal memproses gambar: {e}',
  // result
  'result.title': 'Hasil Analisis',
  'result.flagged': 'Bahan yang ditandai',
  'result.checked': 'Bahan yang diperiksa',
  'result.safeOthers': '{n} bahan lainnya terdeteksi aman',
  'result.cloud': 'Analisis Cloud Gemini',
  'result.composition': 'Komposisi',
  'result.save': 'Simpan ke Riwayat',
  'result.saved': 'Tersimpan ✓',
  'result.savedToast': 'Tersimpan ke Riwayat',
  'result.scanAgain': 'Pindai Ulang',
  'result.tips':
      'Tips: cari logo Halal BPJPH atau sertifikat halal resmi pada kemasan.',
  'result.amanDesc': 'Tidak ada bahan berisiko terdeteksi',
  'result.cekDesc': '{n} bahan perlu dicek sumbernya',
  'result.berisikoDesc': '{n} bahan tidak halal ditemukan',
  'result.amanSummary': 'Bahan umum, tidak ada yang dicurigai.',
  'result.amanSummaryList': '{list} dst. tidak ada yang dicurigai.',
  'result.noName': 'Produk tanpa nama',
  'result.cekLanjutTag': 'CEK LANJUT',
  // status
  'status.aman': 'AMAN',
  'status.cekLanjut': 'CEK LANJUT',
  'status.berisiko': 'BERISIKO',
  // misc
  'misc.yesterdayShort': 'Kemarin',
  'misc.months': 'Jan|Feb|Mar|Apr|Mei|Jun|Jul|Agu|Sep|Okt|Nov|Des',
};

// ── English ───────────────────────────────────────────────────────────
const Map<String, String> _stringsEn = {
  'nav.home': 'Home',
  'nav.scan': 'Scan',
  'nav.history': 'History',
  'nav.scanSemantic': 'Scan ingredients',
  'home.greeting': 'Assalamu’alaikum, {name} 👋',
  'home.greetingAnon': 'Assalamu’alaikum 👋',
  'home.headline': 'Scan the ingredient label,\nknow the halal risk in seconds.',
  'home.cta': 'SCAN',
  'home.ctaSub': 'Tap to scan the ingredient list',
  'home.statScanned': 'Products scanned',
  'home.statReview': 'Needs review',
  'home.recent': 'Recent scans',
  'home.viewAll': 'See all',
  'home.emptyTitle': 'No history yet',
  'home.emptySub': 'Start with the SCAN button above.',
  'home.disclaimer':
      'HalalScan is an initial screening tool, not a halal certification. '
      'Check official BPJPH certification for certainty.',
  'home.eduTitle': 'Ingredients to watch out for',
  'home.eduSub': 'Commonly flagged ingredients',
  'home.eduSeeAll': 'Learn more',
  'settings.title': 'Settings',
  'settings.langSection': 'Language',
  'settings.langDesc':
      'English support is required for international judges and demo videos.',
  'settings.nameSection': 'Display name',
  'settings.nameHint': 'e.g. Rina',
  'settings.nameDesc':
      'Shown in the Home greeting. Leave empty for a nameless greeting.',
  'settings.aiSection': 'AI path',
  'settings.onDevice': '🟢 On-device',
  'settings.onDeviceBadge': 'READY · OFFLINE',
  'settings.onDeviceSub': 'OCR + local additive database (200+ entries).',
  'settings.deepCheck': '☁️ Deep-check',
  'settings.deepCheckBadge': 'WAITING FOR NETWORK',
  'settings.deepCheckSub': 'Gemini Cloud — activates when Firebase AI Logic connects.',
  'settings.privacySection': 'Privacy',
  'settings.privacy':
      'Scan history is stored locally on the device (SharedPreferences). '
      'No photos are sent to a server. When cloud deep-check is active, '
      'only the ingredient text is sent.',
  'settings.aboutSection': 'About',
  'settings.about':
      'Initial screening powered by on-device AI. Not a halal status '
      'determination. Always check the official BPJPH halal mark on the pack.',
  'history.title': 'History',
  'history.searchHint': 'Search products...',
  'history.filterAll': 'All',
  'history.filterSafe': 'Safe',
  'history.filterCheck': 'Check',
  'history.filterRisky': 'Risky',
  'history.emptyTitle': 'No history yet',
  'history.emptySub': 'Products you scan will appear here.',
  'history.deleted': 'History deleted',
  'history.today': 'TODAY',
  'history.week': 'THIS WEEK',
  'history.older': 'OLDER',
  'history.yesterday': 'Yesterday, {t}',
  'camera.title': 'Scan Ingredients',
  'camera.onDevice': '⚡ On-device',
  'camera.frameHint': 'Place the ingredient list inside the frame',
  'camera.flashOn': 'Flash on',
  'camera.flashOff': 'Flash off',
  'camera.gallery': 'Gallery',
  'camera.manual': 'Type',
  'camera.error': 'Could not open camera: {e}',
  'manual.title': 'Type Ingredients',
  'manual.hint': 'Copy the ingredient list from the package',
  'manual.placeholder':
      'Example:\nWheat flour, sugar, vegetable oil, gelatin, soy lecithin (E322), artificial flavouring...',
  'manual.analyze': 'Analyze',
  'manual.analyzing': 'Analyzing...',
  'manual.empty': 'Type the ingredient list first.',
  'proc.title': 'Analyzing…',
  'proc.airplane': '✈ Airplane mode',
  'proc.step1': 'Reading ingredient list',
  'proc.step1Sub': '{n} ingredients read from the photo, on-device',
  'proc.step2': 'On-device triage',
  'proc.step2Sub': 'matched against 200+ local additive entries',
  'proc.step3': 'Cloud deep-check — waiting',
  'proc.step3Sub':
      '{n} ambiguous ingredient (E471). You can open the early result now; '
      'deep-check resumes automatically when the network returns',
  'proc.viewResult': 'VIEW EARLY RESULT →',
  'proc.disclaimer':
      'The user is never locked on this screen. Early verdict target < 2 seconds.',
  'proc.error': 'Could not process image: {e}',
  'result.title': 'Analysis Result',
  'result.flagged': 'Flagged ingredients',
  'result.checked': 'Ingredients checked',
  'result.safeOthers': '{n} other ingredients detected safe',
  'result.cloud': 'Gemini Cloud Analysis',
  'result.composition': 'Composition',
  'result.save': 'Save to History',
  'result.saved': 'Saved ✓',
  'result.savedToast': 'Saved to History',
  'result.scanAgain': 'Scan Again',
  'result.tips':
      'Tip: look for the Halal BPJPH logo or official halal certificate on the pack.',
  'result.amanDesc': 'No risky ingredients detected',
  'result.cekDesc': '{n} ingredients need source checking',
  'result.berisikoDesc': '{n} non-halal ingredients found',
  'result.amanSummary': 'Common ingredients, nothing suspicious.',
  'result.amanSummaryList': '{list} etc. — nothing suspicious.',
  'result.noName': 'Unnamed product',
  'result.cekLanjutTag': 'CHECK',
  'status.aman': 'SAFE',
  'status.cekLanjut': 'CHECK',
  'status.berisiko': 'RISKY',
  'misc.yesterdayShort': 'Yesterday',
  'misc.months': 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec',
};
