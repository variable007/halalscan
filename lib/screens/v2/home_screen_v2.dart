import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/scan_result.dart';
import '../../services/ai_scan_service.dart';
import '../../services/history_store.dart';
import '../../services/l10n.dart';
import '../../services/user_profile.dart';
import '../../theme/ui.dart';
import '../camera_screen.dart';
import '../processing_screen.dart';
import '../result_screen.dart';
import '../settings_screen.dart';
import 'scan_tile_v2.dart';
import 'v2_ingredient_card.dart';
import 'v2_tokens.dart';

/// Home v2 — 1:1 implementation of mockups/halalscan-home-v2-mockup.html.
/// Glass SCAN card inside the header, Recent scans with sample CTA,
/// Ingredients-to-watch card, centered disclaimer.
class HomeScreenV2 extends StatefulWidget {
  const HomeScreenV2({super.key, this.onSeeAll});

  /// Switch the shell to the History tab. Pushing HistoryScreen as a new
  /// route produced a different-looking screen (own Scaffold, no bottom bar),
  /// so "See all" must change tabs instead.
  final VoidCallback? onSeeAll;

  @override
  State<HomeScreenV2> createState() => _HomeScreenV2State();
}

class _HomeScreenV2State extends State<HomeScreenV2> {
  List<ScanResult> _recent = [];

  @override
  void initState() {
    super.initState();
    // History can change while this screen is hidden (a scan started from the
    // Scan tab), so refresh on store events instead of only on init.
    HistoryStore.instance.addListener(_onHistoryChanged);
    _refresh();
  }

  @override
  void dispose() {
    HistoryStore.instance.removeListener(_onHistoryChanged);
    super.dispose();
  }

  void _onHistoryChanged() {
    if (!mounted) return;
    setState(() => _recent = HistoryStore.instance.all().take(2).toList());
  }

  Future<void> _refresh() async {
    final all = await HistoryStore.instance.load();
    if (!mounted) return;
    setState(() => _recent = all.take(2).toList());
  }

  // ---- actions ----

  Future<void> _openScanner() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
    if (mounted) await _refresh();
  }

  Future<void> _openGallery() async {
    final picker = ImagePicker();
    final XFile? file;
    try {
      file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2000,
        imageQuality: 90,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t.f('camera.error', {'e': '$e'}))),
      );
      return;
    }
    if (file == null || !mounted) return;
    await _runPipeline(file.path);
  }

  Future<void> _runPipeline(String imagePath) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProcessingScreen(imagePath: imagePath),
      ),
    );
    if (result == null || !mounted) return;
    if (result.outcome == ScanOutcome.ok) {
      await HistoryStore.instance.add(result);
    }
    if (!mounted) return;
    // PUSH (not pushReplacement): replacing this route resolves the awaited
    // future immediately, so Home never refreshed and the first scan stayed
    // invisible until the app was restarted.
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
    if (mounted) await _refresh();
  }

  /// "Try a sample label" — runs the REAL pipeline (on-device triage +
  /// cloud deep-check) so the demo matches a genuine scan instead of
  /// popping a pre-baked verdict out of nowhere. It is NOT written to the
  /// scan history, so a fresh install stays empty and honest.
  Future<void> _runSample() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = AiScanService.instance.scanFromText(_sampleIngredients);
      // Publish to the live cloud channel so the result screen picks up the
      // explanation even though it is opened after the request started.
      AiScanService.instance.cloudResult.value =
          result.copyWith(productName: t('result.sampleName'));
      if (result.perluCloud) {
        AiScanService.instance
            .runCloudDeepCheck(result.rawText ?? '', scanId: result.scanId);
      }
      // Same on-device Nano triage the camera path runs, so the hybrid badge
      // on the result screen is populated for the sample too. The DB verdict
      // is already final; a null answer just means Nano is unavailable.
      unawaited(AiScanService.instance.nanoTriage(
        result.rawText ?? '',
        result.issues.map((i) => '${i.name}: ${i.reason}').join('; '),
      ));
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            result: result.copyWith(productName: t('result.sampleName')),
            autoSave: false,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _busy = false;

  String get _sampleIngredients => 'Wheat flour, sugar, vegetable oil, '
      'gelatin, E471, soy lecithin (E322), carmine (E120), artificial '
      'flavouring, salt.';

  String _greeting() {
    final name = UserProfile.instance.name.trim();
    if (name.isEmpty) return t('home.greetingAnon');
    return t.f('home.greeting', {'name': name});
  }

  @override
  Widget build(BuildContext context) {
    // Subscribe so the greeting updates the moment the display name is
    // changed in Settings (Home lives inside an IndexedStack and would
    // otherwise never rebuild).
    return AnimatedBuilder(
      animation: UserProfile.instance,
      builder: (context, _) => _buildBody(),
    );
  }

  Widget _buildBody() {
    return Scaffold(
      backgroundColor: V2.page,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('home.recent'), style: _sectionTitle),
                  const SizedBox(height: 12),
                  _recentSection(),
                  const SizedBox(height: 26),
                  const V2IngredientCard(),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      t('home.disclaimer'),
                      textAlign: TextAlign.center,
                      style: tx(
                        size: 11.5,
                        color: V2.inkFaint,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle get _sectionTitle => tx(
        size: 17.5,
        weight: FontWeight.w800,
        color: V2.ink,
        letterSpacing: -0.1,
      );

  // ---- header (green gradient + glass scan card) ----

  Widget _header() => Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: V2.headerGradient,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
        child: Stack(
          children: [
            // decorative radial glow, top-right
            Positioned(
              right: -70,
              top: -90,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.14),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _topbar(),
                    const SizedBox(height: 20),
                    Text(_greeting(),
                        style: tx(
                            size: 15,
                            weight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.88))),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 330,
                      child: Text(t('home.headline'),
                          style: tx(
                            size: 24,
                            weight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.28,
                            letterSpacing: -0.35,
                          )),
                    ),
                    const SizedBox(height: 20),
                    _scanCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _topbar() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: const Center(
                  child: Text(
                    'حلال',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.0,
                      fontFamily: 'Noto Naskh Arabic',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Text('HalalScan',
                  style: tx(
                      size: 21,
                      weight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.2)),
            ],
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                ),
              ),
              child: const Icon(Icons.settings_outlined,
                  size: 22, color: Colors.white),
            ),
          ),
        ],
      );

  Widget _scanCard() => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(V2.radius),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.38),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            // SCAN main row
            GestureDetector(
              onTap: _busy ? null : _openScanner,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.document_scanner_outlined,
                          size: 27, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t('home.cta'),
                              style: tx(
                                  size: 19,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 1.96)), // 0.14em @19px
                          const SizedBox(height: 3),
                          Text(t('home.ctaSub'),
                              style: tx(
                                  size: 13,
                                  weight: FontWeight.w500,
                                  color:
                                      Colors.white.withValues(alpha: 0.82))),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        size: 22, color: Colors.white),
                  ],
                ),
              ),
            ),
            // divider
            Container(
                height: 1,
                color: Colors.white.withValues(alpha: 0.28)),
            // gallery row
            GestureDetector(
              onTap: _busy ? null : _openGallery,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.image_outlined,
                        size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(t('home.galleryRow'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tx(
                              size: 13.5,
                              weight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  // ---- recent scans ----

  Widget _recentSection() {
    if (_recent.isEmpty) return _emptyCard();
    return Column(
      children: [
        for (final r in _recent)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ScanTileV2(
              result: r,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ResultScreen(result: r)),
              ),
            ),
          ),
        if (_recent.isNotEmpty)
          GestureDetector(
            onTap: widget.onSeeAll,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              alignment: Alignment.center,
              child: Text(t('home.viewAll'),
                  style: tx(
                      size: 14,
                      weight: FontWeight.w800,
                      color: V2.greenSolid)),
            ),
          ),
      ],
    );
  }

  Widget _emptyCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
        decoration: BoxDecoration(
          color: V2.card,
          borderRadius: BorderRadius.circular(V2.radius),
          border: Border.all(color: V2.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0B103C26),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: V2.emptyIconBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.document_scanner_outlined,
                  size: 30, color: V2.greenSolid),
            ),
            const SizedBox(height: 14),
            Text(t('home.emptyTitle'),
                style: tx(size: 16.5, weight: FontWeight.w800, color: V2.ink)),
            const SizedBox(height: 5),
            Text(t('home.emptySubV2'),
                textAlign: TextAlign.center,
                style: tx(size: 13.5, color: V2.inkSoft, height: 1.45)),
            const SizedBox(height: 18),
            // sample CTA
            GestureDetector(
              onTap: _busy ? null : _runSample,
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: V2.ctaGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x470E8A54),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_busy)
                      const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    else
                      const Icon(Icons.play_arrow_rounded,
                          size: 17, color: Colors.white),
                    const SizedBox(width: 9),
                    Text(t('home.sampleBtn'),
                        style: tx(
                            size: 15,
                            weight: FontWeight.w700,
                            color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 11),
            Text(t('home.sampleCaption'),
                style: tx(size: 12.5, weight: FontWeight.w500,
                    color: V2.inkFaint)),
          ],
        ),
      );
}
