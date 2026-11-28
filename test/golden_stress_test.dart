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
  });

  Future<void> seed() async {
    SharedPreferences.setMockInitialValues({});
    await HistoryStore.instance.clear();
    // Frozen clock: rendered timestamps must be identical on every run.
    AppClock.now = () => DateTime(2026, 11, 12, 10, 24);
    addTearDown(AppClock.reset);
    await HistoryStore.instance.add(ScanResult(
      timestamp: AppClock.now(),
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
  }

  testWidgets('320dp narrow home', (tester) async {
    await seed();
    tester.view.physicalSize = const Size(960, 1704);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HalalScanApp());
    // Splash holds ~1.7 s; pump past it so no timer is left pending.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('textScale 1.3 home', (tester) async {
    await seed();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: HalalScanApp(),
    ));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    final ex = tester.takeException();
    if (ex != null) debugPrint('STRESS1: $ex');
    expect(ex, isNull);
  });

  testWidgets('textScale 1.3 result', (tester) async {
    await seed();
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final r = ScanResult(
      timestamp: DateTime(2026, 11, 12, 10, 24),
      productName: 'Choco Pie Korea',
      status: ScanStatus.cekLanjut,
      issues: [
        IngredientIssue(
            name: 'E471 (Emulsifier)',
            reason: 'Mono- & digliserida, sumber lemak tidak jelas.',
            issueStatus: ScanStatus.cekLanjut),
      ],
      confidence: 0.92,
      isOnDevicePath: true,
      rawText: 'Tepung terigu, gula, gelatin, garam, E471',
      country: 'Korea Selatan',
    );
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Tok.em)
            .copyWith(primary: Tok.em, surface: Colors.white),
        scaffoldBackgroundColor: Tok.bg,
        fontFamily: 'PlusJakartaSans',
      ),
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: ResultScreen(result: r),
      ),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(tester.takeException(), isNull);
  });
}
