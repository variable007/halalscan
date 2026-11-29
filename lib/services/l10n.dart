/// App-wide strings — English only (hackathon requirement: min. English).
/// Kept as a lookup API (`t('nav.home')`) so screens don't need refactors.
class T {
  T._();
  static final T instance = T._();

  void refresh() {} // no-op, kept for compatibility

  String call(String key) => _strings[key] ?? key;

  /// Interpolation: `t.f('a.b', {'n': '3'})`.
  String f(String key, Map<String, String> vars) {
    var s = call(key);
    vars.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }
}

/// Shorthand global: `t('nav.home')`.
final t = T.instance;

const Map<String, String> _strings = {
  // nav
  'nav.home': 'Home',
  'nav.scan': 'Scan',
  'nav.history': 'History',
  'nav.scanSemantic': 'Scan ingredients',
  // home
  'home.greeting': 'Welcome, {name} 👋',
  'home.greetingAnon': 'Welcome 👋',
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
      'Check the official halal certification recognised in your country.',
  'home.eduTitle': 'Ingredients to watch out for',
  'home.eduSub': 'Commonly flagged ingredients',
  'home.eduSeeAll': 'Learn more',
  'home.eduTitleScreen': 'Ingredient encyclopedia',
  'home.eduSearch': 'Search additive name or E-code',
  'home.eduEmpty': 'No additives match that search.',
  'home.galleryRow': 'or choose from gallery',
  'home.sampleBtn': 'Try a sample label',
  'home.sampleCaption': 'See a full result instantly — no product needed',
  'home.emptySubV2': 'Your scan results will appear here.',
  // settings
  'settings.title': 'Settings',
  'settings.langSection': 'Language',
  'settings.langDesc': 'HalalScan runs in English.',
  'settings.nameSection': 'Display name',
  'settings.nameHint': 'e.g. Rina',
  'settings.nameDesc':
      'Shown in the Home greeting. Leave empty for a nameless greeting.',
  'settings.aiSection': 'AI path',
  'settings.onDevice': '🟢 On-device',
  'settings.onDeviceBadge': 'READY · OFFLINE',
  'settings.onDeviceSub': 'OCR + local additive database, on this device.',
  'settings.deepCheck': '☁️ Deep-check',
  'settings.deepCheckBadge': 'GEMINI CLOUD',
  'settings.deepCheckSub':
      'Gemini via Firebase AI Logic — sends only the ingredient text.',
  'settings.privacySection': 'Privacy',
  'settings.privacy':
      'Scan history is stored locally on this device. No photos ever leave '
      'your phone. When the cloud deep-check runs, only the ingredient text '
      'is sent — never the image.',
  'settings.aboutSection': 'About',
  'settings.about':
      'Initial screening powered by on-device AI. Not a halal certification. '
      'Always check the official halal mark recognised in your country.',
  // history
  'history.title': 'History',
  'history.searchHint': 'Search products...',
  'history.filterAll': 'All',
  'history.filterSafe': 'Safe',
  'history.filterCheck': 'Check',
  'history.filterRisky': 'Risky',
  'history.emptyTitle': 'No history yet',
  'history.emptySub': 'Products you scan will appear here.',
  'history.deleted': 'History deleted',
  'history.renamed': 'Scan renamed',
  'history.today': 'TODAY',
  'history.week': 'THIS WEEK',
  'history.older': 'OLDER',
  'history.yesterday': 'Yesterday, {t}',
  // camera
  'camera.title': 'Scan Ingredients',
  'camera.onDevice': '⚡ On-device',
  'camera.frameHint': 'Place the ingredient list inside the frame',
  'camera.flashOn': 'Flash on',
  'camera.flashOff': 'Flash off',
  'camera.gallery': 'Gallery',
  'camera.manual': 'Type',
  'camera.error': 'Could not open camera: {e}',
  // manual input
  'manual.title': 'Type Ingredients',
  'manual.hint': 'Copy the ingredient list from the package',
  'manual.placeholder':
      'Example:\nWheat flour, sugar, vegetable oil, gelatin, soy lecithin (E322), artificial flavouring...',
  'manual.analyze': 'Analyze',
  'manual.analyzing': 'Analyzing...',
  'manual.empty': 'Type the ingredient list first.',
  // processing
  'proc.title': 'Analyzing…',
  'proc.airplane': '✈ Offline',
  'proc.online': '⚡ On-device',
  'result.noList': 'No ingredient list found — point the camera at the Ingredients / Komposisi panel on the packaging.',
  'result.unreadable': "Couldn't read this label — try a closer, well-lit photo of the Ingredients panel.",
  'proc.step1': 'Reading ingredient list',
  'proc.step1Sub': '{n} ingredients read from the photo, on-device',
  'proc.step2': 'On-device triage',
  'proc.step2Sub': 'matched against the local additive database',
  'proc.step3': 'Cloud deep-check — waiting',
  'proc.step3Done': 'Cloud deep-check — done',
  'proc.step3Failed': 'Cloud deep-check — unavailable',
  'proc.step3Sub':
      '{n} ambiguous ingredient (E471). You can open the early result now; '
      'deep-check resumes automatically when the network returns',
  'proc.viewResult': 'VIEW EARLY RESULT →',
  'proc.disclaimer':
      'The user is never locked on this screen. Early verdict target < 2 seconds.',
  'proc.error': 'Could not process image: {e}',
  // result
  'result.title': 'Analysis Result',
  'result.flagged': 'Ingredients needing a source check',
  'result.checked': 'Ingredients checked',
  'result.safeOthers': '{n} other ingredients detected safe',
  'result.cloudPending':
      'Getting an AI explanation for the flagged ingredients… If this takes '
      'long, check your connection. The on-device verdict is already final.',
  'result.cloud': 'Gemini Cloud Analysis',
  'result.composition': 'Composition',
  'result.save': 'Save to History',
  'result.saved': 'Saved ✓',
  'result.savedToast': 'Saved to History',
  'result.removeFromHistory': 'Remove from History',
  'result.removedToast': 'Removed from History',
  'result.scanAgain': 'Scan Again',
  'result.tips':
      'Look for the official halal mark recognised in your country — for '
      'example BPJPH in Indonesia, JAKIM in Malaysia, or your local authority.',
  'result.amanDesc': 'No risky ingredients detected',
  'result.cekDesc': '{n} ingredients need source checking',
  'result.berisikoDesc': '{n} non-halal ingredients found',
  'result.amanSummary': 'Common ingredients, nothing suspicious.',
  'result.amanSummaryList': '{list} etc. — nothing suspicious.',
  'result.noName': 'Unnamed scan',
  'result.sampleName': 'Sample label',
  'result.rename': 'Rename',
  'result.renameTitle': 'Name this scan',
  'result.renameHint': 'e.g. Chocolate biscuit',
  'result.renameCancel': 'Cancel',
  'result.renameEmpty': 'Leave empty to use "Unnamed scan"',
  'result.renamedToast': 'Scan renamed',
  'result.nameEditHint': 'Tap to rename',
  'result.cekLanjutTag': 'CHECK',
  // status
  'status.aman': 'SAFE',
  'status.cekLanjut': 'CHECK',
  'status.berisiko': 'RISKY',
  // misc
  'misc.yesterdayShort': 'Yesterday',
  'misc.months': 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec',
};
