import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halalscan/main.dart';
import 'package:halalscan/widgets/app_shell.dart';
import 'package:halalscan/screens/history_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HalalScanApp());
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // First run lands on onboarding — skip to the shell.
    final skip = find.text('Skip');
    if (skip.evaluate().isNotEmpty) {
      await tester.tap(skip.last);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }
  }

  testWidgets('LAYOUT: nav bar bottom, body visible, fab centered', (tester) async {
    await pumpApp(tester);

    // 1. app fills screen (logical px = physical / dpr)
    final appRect = tester.getRect(find.byType(HalalScanApp));
    expect(appRect.height, 844);
    expect(appRect.width, 390);

    // 2. bottom nav bar sits at BOTTOM, not filling screen
    final navs = find.byType(AppShell);
    expect(navs, findsWidgets);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.bottomNavigationBar, isNotNull,
        reason: 'nav bar must be attached to Scaffold');
    final navRect = tester.getRect(find.byWidget(scaffold.bottomNavigationBar!));
    expect(navRect.bottom, 844,
        reason: 'nav must anchor to bottom of screen');
    expect(navRect.height, lessThan(120),
        reason: 'nav bar must not fill the screen');
    expect(navRect.height, greaterThan(50));

    // 3. body content actually rendered (Beranda title visible)
    expect(find.text('HalalScan'), findsOneWidget,
        reason: 'brand wordmark must render in header');
    expect(find.text('Home'), findsWidgets);
    expect(find.text('History'), findsWidgets);

    // 4. scan FAB is horizontally centered
    final scanLabels = find.text('Scan');
    expect(scanLabels, findsWidgets, reason: 'scan label must exist');
    final rect = tester.getRect(scanLabels.first);
    final frac = rect.center.dx / 390;
    expect(frac, closeTo(0.5, 0.03),
        reason: 'scan must be centered, got ${frac.toStringAsFixed(4)}');

    // 5. no overflow errors
    expect(tester.takeException(), isNull);
  });

  testWidgets('LAYOUT: history tab renders content, not empty', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('History').last);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.byType(HistoryScreen), findsOneWidget);
    final r = tester.getRect(find.byType(HistoryScreen));
    expect(r.height, greaterThan(400), reason: 'history must occupy real space');
    expect(tester.takeException(), isNull);
  });
}
