import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halalscan/main.dart';
import 'package:halalscan/theme/tok.dart';
import 'package:halalscan/services/clock.dart';
import 'package:halalscan/services/history_store.dart';
import 'package:halalscan/models/scan_result.dart';
import 'package:halalscan/screens/result_screen.dart';
import 'package:halalscan/screens/history_screen.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final bytes = File(p).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('PlusJakartaSans', [
      'assets/fonts/PlusJakartaSans-Regular.ttf',
      'assets/fonts/PlusJakartaSans-Medium.ttf',
      'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
      'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
    ]);
    final icons =
        '${Platform.environment['FLUTTER_ROOT'] ?? '/home/ubuntu/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(icons).existsSync()) {
      await _loadFont('MaterialIcons', [icons]);
    }
  });

  /// Fixed instant so any rendered clock text is identical on every run.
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
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('golden: home', (tester) async {
    await pumpApp(tester);
    await expectLater(
        find.byType(HalalScanApp), matchesGoldenFile('goldens/home.png'));
  });

  testWidgets('golden: history empty', (tester) async {
    await pumpApp(tester);
    // Splash → onboarding (first run) → skip to shell, then open History tab.
    await tester.tap(find.text('Skip').last);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await tester.tap(find.text('History').last);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await expectLater(find.byType(HistoryScreen),
        matchesGoldenFile('goldens/history_empty.png'));
  });

  testWidgets('golden: history with data + groups', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Skip').last);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    final now = fixedNow;
    await HistoryStore.instance.add(ScanResult(
      timestamp: now,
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
      confidence: 0.9,
      isOnDevicePath: true,
      rawText:
          'Tepung terigu, gula, sirup jagung, minyak nabati, kakao bubuk, susu bubuk, gelatin, garam, E471, lesitin kedelai, perisa',
      country: 'Korea Selatan',
    ));
    await HistoryStore.instance.add(ScanResult(
      timestamp: now.subtract(const Duration(days: 2)),
      productName: 'Ramen Pedas Jepang',
      status: ScanStatus.aman,
      issues: [],
      confidence: 0.95,
      isOnDevicePath: true,
      country: 'Jepang',
    ));
    await tester.tap(find.text('History').last);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    await expectLater(find.byType(HistoryScreen),
        matchesGoldenFile('goldens/history_data.png'));
  });

  testWidgets('golden: result cek-lanjut', (tester) async {
    await pumpApp(tester);
    final r = ScanResult(
      timestamp: DateTime(2026, 11, 12, 10, 24),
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
      confidence: 0.92,
      isOnDevicePath: true,
      rawText:
          'Tepung terigu, gula, sirup jagung, minyak nabati, kakao bubuk, susu bubuk, gelatin, garam, E471, lesitin kedelai, perisa',
      ingredients: const [
        'Tepung terigu',
        'Gula',
        'Sirup jagung',
        'Minyak nabati',
        'Kakao bubuk',
        'Susu bubuk',
        'Gelatin',
        'Garam',
        'E471',
        'Lesitin kedelai',
        'Perisa',
      ],
      country: 'Korea Selatan',
    );
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Tok.em,
          brightness: Brightness.light,
        ).copyWith(primary: Tok.em, secondary: Tok.em, surface: Colors.white),
        scaffoldBackgroundColor: Tok.bg,
        fontFamily: 'PlusJakartaSans',
        dividerColor: Tok.line,
      ),
      home: ResultScreen(result: r),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    await expectLater(find.byType(ResultScreen),
        matchesGoldenFile('goldens/result_cek.png'));
  });
}
