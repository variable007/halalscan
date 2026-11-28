import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halalscan/services/ai_scan_service.dart';
import 'package:halalscan/services/history_store.dart';

/// Name fixes N1/N2 — the composition panel is the primary scan target, and
/// it carries no product name. Old behaviour promoted the top OCR line and
/// titled 8 real scans "Serving size", "About E", "AOIER OTHER",
/// "TICALCUM PHOSPHATE".
void main() {
  group('N2 — no product name in frame', () {
    test('composition-only capture is "Unnamed scan", not a panel header', () {
      final r = AiScanService.instance.scanFromText(
        'INGREDIENTS: Sugar, Gelatin, Vegetable Oil, E471, Salt\n'
        'Serving size 1 piece',
      );
      expect(r.productName, isNull);
      expect(r.displayTitle, startsWith('Unnamed scan'));
      expect(r.displayTitle.toLowerCase(), isNot(contains('serving')));
      // First flagged additive disambiguates otherwise-identical scans.
      expect(r.displayTitle, contains('·'));
    });

    test('nutrition panel is never the title', () {
      final r = AiScanService.instance.scanFromText(
        'Nutrition Facts\nServing size 25 g\nAmount per serving\n'
        'INGREDIENTS: Sugar, Salt, Gelatin',
      );
      expect(r.displayTitle.toLowerCase(), isNot(contains('serving')));
      expect(r.displayTitle.toLowerCase(), isNot(contains('nutrition')));
    });

    test('capitalised ingredient line is not a product name', () {
      final r = AiScanService.instance.scanFromText(
        'TICALCUM PHOSPHATE\nINGREDIENTS: Sugar, Salt, Gelatin',
      );
      expect(r.productName, isNull);
    });

    test('OCR caps junk is rejected', () {
      final r = AiScanService.instance.scanFromText(
        'AOIER OTHER\nINGREDIENTS: Sugar, Salt, Gelatin',
      );
      expect(r.productName, isNull);
    });

    test('a real product label still keeps its name (no regression)', () {
      final r = AiScanService.instance.scanFromText(
        'Choco Pie Korea\nINGREDIENTS: Sugar, Wheat Flour, Gelatin, Salt',
      );
      expect(r.productName, 'Choco Pie Korea');
      expect(r.displayTitle, 'Choco Pie Korea');
    });
  });

  group('N1 — rename persists and is never overwritten', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      HistoryStore.instance.clear();
    });

    test('rename writes the user name and locks it', () async {
      final r = AiScanService.instance.scanFromText(
        'Serving size 1 piece\nINGREDIENTS: Sugar, Salt, E471',
      );
      expect(r.productName, isNull);
      await HistoryStore.instance.add(r);

      final updated =
          await HistoryStore.instance.rename(r.timestamp, '  Chocolate   biscuit ');
      expect(updated, isNotNull);
      expect(updated!.productName, 'Chocolate biscuit');
      expect(updated.nameLocked, isTrue);

      final stored = await HistoryStore.instance.load();
      expect(stored.first.productName, 'Chocolate biscuit');
    });

    test('cloud copyWith never touches the user name', () async {
      final r = AiScanService.instance.scanFromText(
        'Serving size 1 piece\nINGREDIENTS: Sugar, Salt, E471',
      );
      await HistoryStore.instance.add(r);
      final renamed =
          await HistoryStore.instance.rename(r.timestamp, 'My biscuit');

      final afterCloud = renamed!.copyWith(
        cloudExplanation: 'Cloud answer',
        cloudDone: true,
      );
      expect(afterCloud.productName, 'My biscuit');
      expect(afterCloud.nameLocked, isTrue);
    });

    test('empty rename returns to "Unnamed scan"', () async {
      final r = AiScanService.instance.scanFromText(
        'INGREDIENTS: Sugar, Salt, E471',
      );
      await HistoryStore.instance.add(r);
      await HistoryStore.instance.rename(r.timestamp, 'Temp');
      final cleared = await HistoryStore.instance.rename(r.timestamp, '   ');
      expect(cleared!.productName, isNull);
      expect(cleared.displayTitle, startsWith('Unnamed scan'));
    });
  });
}
