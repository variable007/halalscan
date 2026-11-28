import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halalscan/main.dart';
import 'package:halalscan/services/history_store.dart';
import 'package:halalscan/models/scan_result.dart';

/// Bug 6 — the UI must hold at every resolution: small phones (320dp),
/// large phones, tablets (800dp) and text scale 1.3. Overflow shows up as an
/// exception in the test binding, so "no exception" is the assertion.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader('PlusJakartaSans');
    for (final p in [
      'assets/fonts/PlusJakartaSans-Regular.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
    ]) {
      loader.addFont(
          Future.value(ByteData.view(File(p).readAsBytesSync().buffer)));
    }
    await loader.load();
  });

  Future<void> seed() async {
    SharedPreferences.setMockInitialValues({});
    await HistoryStore.instance.clear();
    await HistoryStore.instance.add(ScanResult(
      timestamp: DateTime(2026, 11, 12, 10, 24),
      productName: 'Premium Snack Bar Chocolate',
      status: ScanStatus.berisiko,
      issues: const [],
      confidence: 0.8,
      isOnDevicePath: true,
      country: 'Indonesia',
    ));
  }

  Future<void> pumpAt(WidgetTester tester, Size logical,
      {bool toHistory = false}) async {
    SharedPreferences.setMockInitialValues({});
    await HistoryStore.instance.clear();
    await HistoryStore.instance.add(ScanResult(
      timestamp: DateTime(2026, 11, 12, 10, 24),
      productName: 'Premium Snack Bar Chocolate',
      status: ScanStatus.berisiko,
      issues: const [],
      confidence: 0.8,
      isOnDevicePath: true,
      country: 'Indonesia',
    ));
    tester.view.physicalSize = logical * 3.0;
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HalalScanApp());
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    // First run lands on onboarding; skip it to reach the shell.
    final skip = find.text('Skip');
    if (skip.evaluate().isNotEmpty) {
      await tester.tap(skip.last);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }
    if (toHistory) {
      await tester.tap(find.text('History').last);
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }
  }

  testWidgets('320dp small phone — home', (tester) async {
    await pumpAt(tester, const Size(320, 640));
    expect(tester.takeException(), isNull);
  });

  testWidgets('320dp small phone — history tab', (tester) async {
    await pumpAt(tester, const Size(320, 640), toHistory: true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('800dp tablet — home', (tester) async {
    await pumpAt(tester, const Size(800, 1280));
    expect(tester.takeException(), isNull);
  });

  testWidgets('800dp tablet — history tab', (tester) async {
    await pumpAt(tester, const Size(800, 1280), toHistory: true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('landscape phone — home', (tester) async {
    await seed();
    await pumpAt(tester, const Size(800, 360));
    expect(tester.takeException(), isNull);
  });

  testWidgets('textScale 1.3 at 320dp — home', (tester) async {
    await seed();
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: HalalScanApp(),
    ));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(tester.takeException(), isNull);
  });
}
