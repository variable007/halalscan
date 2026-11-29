import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halalscan/main.dart';
import 'package:halalscan/services/clock.dart';
import 'package:halalscan/services/history_store.dart';
import 'package:halalscan/models/scan_result.dart';
import 'package:halalscan/screens/history_screen.dart';
import 'package:halalscan/screens/result_screen.dart';
import 'package:halalscan/screens/settings_screen.dart';

/// Renders submission screenshots at 1170x2532 with fonts AND image assets
/// actually loaded. The golden suite deliberately skips [precacheImage] so its
/// PNGs stay deterministic, which leaves `Image.asset` blank in those files —
/// those goldens are diff fixtures, not marketing material. This exporter is
/// the opposite: it is allowed to run async so the illustrations show up.
Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final bytes = File(p).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

const _assets = <String>[
  'assets/images/onb_1.png',
  'assets/images/onb_2.png',
  'assets/images/onb_3.png',
  'assets/images/logo_mark.png',
];

/// These goldens are marketing output, not diff fixtures: they are written
/// with `--update-goldens` on demand and the files are gitignored. CI must not
/// run them — a missing golden fails the build, and the Arabic/emoji fallback
/// faces are not installed there. Export locally with:
///   flutter test test/screenshot_export_test.dart --update-goldens
const _enabled = bool.fromEnvironment('EXPORT_SCREENSHOTS');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (!_enabled) return;
    const weights = <String, String>{
      'PlusJakartaSans_regular': 'assets/fonts/PlusJakartaSans-Regular.ttf',
      'PlusJakartaSans_400': 'assets/fonts/PlusJakartaSans-Regular.ttf',
      'PlusJakartaSans_500': 'assets/fonts/PlusJakartaSans-Medium.ttf',
      'PlusJakartaSans_600': 'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'PlusJakartaSans_700': 'assets/fonts/PlusJakartaSans-Bold.ttf',
      'PlusJakartaSans_800': 'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
    };
    // GoogleFonts swaps in a weight-suffixed family name and only falls back to
    // the base family at runtime; under flutter_test that fallback silently
    // resolves to Ahem (solid boxes). Registering every synthesized name is what
    // makes these screenshots show real glyphs instead of tofu.
    for (final e in weights.entries) {
      await _loadFont(e.key, [e.value]);
    }
    await _loadFont('PlusJakartaSans', weights.values.toSet().toList());
    // The header wordmark tile renders 'حلال' with family 'Noto Naskh Arabic'.
    // No Arabic face ships with this machine, so alias the bundled DejaVu face
    // (which carries Arabic coverage) to keep the tile readable.
    const dejaVu = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';
    if (File(dejaVu).existsSync()) {
      await _loadFont('Noto Naskh Arabic', [dejaVu]);
    }
    // The greeting ends in 👋; without an emoji face flutter_test renders it as
    // a tofu box that reads as a broken hamburger icon in a screenshot.

    final icons =
        '${Platform.environment['FLUTTER_ROOT'] ?? '/home/ubuntu/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(icons).existsSync()) await _loadFont('MaterialIcons', [icons]);
  });

  final fixedNow = DateTime(2026, 11, 12, 10, 24);

  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await HistoryStore.instance.clear();
    AppClock.now = () => fixedNow;
    addTearDown(AppClock.reset);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HalalScanApp());
    // Decode every bundled illustration for real before the first frame that
    // shows them; without runAsync the asset future never resolves in tests.
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(MaterialApp));
      for (final a in _assets) {
        await precacheImage(AssetImage(a), ctx);
      }
    });
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pump();
  }

  Future<void> shoot(WidgetTester tester, Finder f, String name) async {
    await expectLater(f, matchesGoldenFile('screenshots/$name.png'));
  }

  testWidgets('shot: onboarding', skip: !_enabled, (tester) async {
    await pumpApp(tester);
    await shoot(tester, find.byType(HalalScanApp), '01-onboarding');
  });

  testWidgets('shot: home', skip: !_enabled, (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Skip').last);
    // Home shows a skeleton until its first frame of data lands; pump well past
    // it or the screenshot captures shimmer bars instead of copy.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shoot(tester, find.byType(HalalScanApp), '02-home');
  });

  testWidgets('shot: history', skip: !_enabled, (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Skip').last);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await HistoryStore.instance.add(ScanResult(
      timestamp: fixedNow,
      productName: 'Choco Pie Korea',
      status: ScanStatus.cekLanjut,
      issues: [
        IngredientIssue(
            name: 'Gelatin',
            reason: 'Bisa dari sapi atau babi. Cari logo halal resmi.',
            issueStatus: ScanStatus.cekLanjut),
        IngredientIssue(
            name: 'E471 (Emulsifier)',
            reason: 'Mono- & digliserida, sumber lemak tidak jelas.',
            issueStatus: ScanStatus.cekLanjut),
      ],
      confidence: 0.82,
      isOnDevicePath: true,
      rawText: 'Tepung terigu, gula, gelatin, E471, lesitin kedai',
      country: 'Indonesia',
      ingredients: const ['Tepung terigu', 'Gula', 'Gelatin', 'E471'],
    ));
    await HistoryStore.instance.add(ScanResult(
      timestamp: fixedNow.subtract(const Duration(hours: 5)),
      productName: 'Ramen Pedas Jepang',
      status: ScanStatus.aman,
      issues: [],
      confidence: 0.94,
      isOnDevicePath: true,
      rawText: 'Tepung terigu, minyak nabati, garam, bumbu',
      country: 'Indonesia',
      ingredients: const ['Tepung terigu', 'Minyak nabati', 'Garam'],
    ));
    await tester.tap(find.text('History').last);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shoot(tester, find.byType(HistoryScreen), '03-history');
  });

  testWidgets('shot: result', skip: !_enabled, (tester) async {
    await pumpApp(tester);
    final r = ScanResult(
      timestamp: fixedNow,
      productName: 'Choco Pie Korea',
      status: ScanStatus.cekLanjut,
      issues: [
        IngredientIssue(
            name: 'Gelatin',
            reason: 'Bisa dari sapi atau babi. Cari logo halal resmi.',
            issueStatus: ScanStatus.cekLanjut),
        IngredientIssue(
            name: 'E471 (Emulsifier)',
            reason: 'Mono- & digliserida, sumber lemak tidak jelas.',
            issueStatus: ScanStatus.cekLanjut),
      ],
      confidence: 0.82,
      isOnDevicePath: true,
      rawText: 'Tepung terigu, gula, sirup jagung, minyak nabati, '
          'kakao bubuk, susu bubuk, gelatin, garam, E471, lesitin kedelai',
      country: 'Indonesia',
      ingredients: const [
        'Tepung terigu', 'Gula', 'Sirup jagung', 'Minyak nabati',
        'Kakao bubuk', 'Susu bubuk', 'Gelatin', 'Garam', 'E471',
        'Lesitin kedelai',
      ],
    );
    await tester.pumpWidget(MaterialApp(home: ResultScreen(result: r)));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await shoot(tester, find.byType(ResultScreen), '04-result');
  });

  testWidgets('shot: settings', skip: !_enabled, (tester) async {
    await pumpApp(tester);
    await tester.pumpWidget(MaterialApp(home: const SettingsScreen()));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await shoot(tester, find.byType(SettingsScreen), '05-settings');
  });
}
