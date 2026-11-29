import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halalscan/models/scan_result.dart';
import 'package:halalscan/screens/result_screen.dart';
import 'package:halalscan/services/ai_scan_service.dart';
import 'package:halalscan/services/history_store.dart';

/// Regressions for the two open bugs in BUGS-v1.5.2.md:
///  A) Recent/History never refreshed after a scan started from the Scan tab
///     (they live in an IndexedStack and were only loaded in initState).
///  B) The result screen kept showing "deep-check in progress" after the
///     cloud check had already finished/failed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ScanResult scan(String text) => AiScanService.instance.scanFromText(text);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await HistoryStore.instance.clear();
  });

  group('A — history store drives every list', () {
    test('add notifies listeners (Home/History refresh without navigation)',
        () async {
      var notifications = 0;
      void listener() => notifications++;
      HistoryStore.instance.addListener(listener);
      addTearDown(() => HistoryStore.instance.removeListener(listener));

      await HistoryStore.instance.add(scan('INGREDIENTS: Sugar, Salt'));
      expect(notifications, 1);
    });

    test('the camera save + result-screen auto-save do not duplicate a scan',
        () async {
      final r = scan('INGREDIENTS: Sugar, Gelatin, E471');
      await HistoryStore.instance.add(r);
      await HistoryStore.instance.add(r); // ResultScreen._save on open
      final all = await HistoryStore.instance.load();
      expect(all.length, 1);
    });

    test('rename and delete notify too', () async {
      final r = scan('INGREDIENTS: Sugar, Salt');
      await HistoryStore.instance.add(r);
      var notifications = 0;
      void listener() => notifications++;
      HistoryStore.instance.addListener(listener);
      addTearDown(() => HistoryStore.instance.removeListener(listener));

      await HistoryStore.instance.rename(r.timestamp, 'Biscuit');
      await HistoryStore.instance.remove(r);
      expect(notifications, 2);
    });
  });

  group('B — cloud pending state matches reality', () {
    testWidgets('failed deep-check renders the offline card, not a spinner',
        (tester) async {
      final r = scan('INGREDIENTS: Sugar, Gelatin, E471, Salt');
      expect(r.perluCloud, isTrue);
      AiScanService.instance.cloudScanId = r.scanId;
      AiScanService.instance.cloudPhase = CloudPhase.failed;
      addTearDown(() => AiScanService.instance.cloudPhase = CloudPhase.idle);

      await tester.pumpWidget(MaterialApp(home: ResultScreen(result: r)));
      await tester.pump();

      expect(find.textContaining('Cloud deep-check unavailable'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a late cloud answer replaces the pending hint',
        (tester) async {
      final r = scan('INGREDIENTS: Sugar, Gelatin, E471, Salt');
      final svc = AiScanService.instance;
      svc.cloudScanId = r.scanId;
      svc.cloudPhase = CloudPhase.waiting;
      svc.cloudResult.value = r;
      addTearDown(() {
        svc.cloudPhase = CloudPhase.idle;
        svc.cloudResult.value = null;
      });

      await tester.pumpWidget(MaterialApp(home: ResultScreen(result: r)));
      await tester.pump();

      svc.cloudResult.value =
          r.copyWith(cloudExplanation: 'Cloud says: check the gelatin.', cloudDone: true);
      svc.cloudPhase = CloudPhase.done;
      await tester.pump();

      expect(find.textContaining('Cloud says'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('C — persistence and save policy', () {
    test('a failed capture keeps its outcome after a reload', () async {
      final r = AiScanService.instance.scanFromText(
        'INFORMASI NILAI GIZI\nTakaran Saji 25 g\nEnergi Total 120 kkal',
      );
      expect(r.outcome, isNot(ScanOutcome.ok));
      await HistoryStore.instance.add(r);

      final stored = (await HistoryStore.instance.load()).first;
      // Before the fix, outcome defaulted to `ok` on reload, so a capture with
      // no ingredient list reopened as a confident SAFE verdict.
      expect(stored.outcome, r.outcome);
      expect(stored.nutritionLikely, r.nutritionLikely);
    });

    testWidgets('a failed capture is never auto-saved to History',
        (tester) async {
      final r = AiScanService.instance.scanFromText(
        'INFORMASI NILAI GIZI\nTakaran Saji 25 g\nEnergi Total 120 kkal',
      );
      await tester.pumpWidget(MaterialApp(home: ResultScreen(result: r)));
      await tester.pump();

      expect(await HistoryStore.instance.load(), isEmpty);
      expect(find.text('Save to History'), findsNothing);
    });

    testWidgets('the Home sample does not pollute History', (tester) async {
      final r = AiScanService.instance.scanFromText(
        'INGREDIENTS: Sugar, Wheat Flour, Gelatin, E471, Salt',
      );
      await tester.pumpWidget(MaterialApp(
        home: ResultScreen(result: r, autoSave: false),
      ));
      await tester.pump();

      expect(await HistoryStore.instance.load(), isEmpty);
    });

    testWidgets('a pending deep-check for another scan claims nothing here',
        (tester) async {
      final mine = scan('INGREDIENTS: Sugar, Gelatin, E471, Salt');
      final other = scan('INGREDIENTS: Sugar, Gelatin, E120, Salt');
      expect(mine.perluCloud, isTrue);

      final svc = AiScanService.instance;
      svc.cloudScanId = other.scanId; // service is busy with a DIFFERENT scan
      svc.cloudPhase = CloudPhase.waiting;
      addTearDown(() {
        svc.cloudPhase = CloudPhase.idle;
        svc.cloudScanId = null;
      });

      await tester.pumpWidget(MaterialApp(home: ResultScreen(result: mine)));
      await tester.pump();

      // Neither a spinner nor an "offline" claim about a scan we know nothing
      // about — the previous code showed the offline card by default.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining("You're offline"), findsNothing);
    });

    test('safe readable composition requests cloud review', () {
      final r = scan('INGREDIENTS: Sugar, Salt, Wheat flour');
      expect(r.status, ScanStatus.aman);
      expect(r.outcome, ScanOutcome.ok);
      expect(r.perluCloud, isTrue);
    });

    testWidgets('failed cloud run publishes settled state', (tester) async {
      final r = scan('INGREDIENTS: Sugar, Salt');
      final svc = AiScanService.instance;
      svc.cloudResult.value = r;
      addTearDown(() {
        svc.cloudPhase = CloudPhase.idle;
        svc.cloudResult.value = null;
      });
      await tester.pumpWidget(MaterialApp(home: ResultScreen(result: r)));
      await tester.pump();
      await svc.runCloudDeepCheck('Sugar, Salt', scanId: r.scanId);
      await tester.pump();
      expect(find.textContaining('Cloud deep-check unavailable'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
