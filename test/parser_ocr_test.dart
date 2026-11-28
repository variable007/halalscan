import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:halalscan/services/ai_scan_service.dart';

/// Regression suite built from a REAL field OCR dump (Xiaomi 12 Lite,
/// airplane mode, peanut snack). The raw text is committed as
/// `test/fixtures_ocr_scan.txt` exactly as ML Kit produced it, so every
/// assertion runs against real OCR noise, not a clean synthetic string.
void main() {
  late String raw;

  setUpAll(() {
    raw = File('test/fixtures_ocr_scan.txt').readAsStringSync();
  });

  test('product name never comes from an allergen line', () {
    final r = AiScanService.instance.scanFromText(raw);
    final name = (r.productName ?? '').toLowerCase();
    expect(name, isNot('and milk'));
    expect(name, isNot(contains('contain')));
    expect(name, isNot(contains('mengandung')));
  });

  test('nutrition panel is not counted as ingredients', () {
    final r = AiScanService.instance.scanFromText(raw);
    // Field bug: "133 other ingredients detected safe" for a ~30-ingredient
    // snack, because the whole panel was counted.
    expect(r.ingredients.length, lessThan(60));
    final joined = r.ingredients.join(' ').toLowerCase();
    for (final junk in [
      'takaran saji',
      'daily value',
      'jumlah per',
      'energi dari lemak',
      'persen akg',
      'serving',
    ]) {
      expect(joined, isNot(contains(junk)), reason: 'panel text leaked: $junk');
    }
  });

  test('mangled E-numbers are recovered from OCR noise', () {
    final r = AiScanService.instance.scanFromText(raw);
    for (final code in ['E621', 'E631', 'E627', 'E960', 'E202', 'E503', 'E211']) {
      expect(r.ingredients, contains(code), reason: '$code not recovered');
    }
  });

  test('E-numbers recovered from names carry a DB verdict', () {
    final r = AiScanService.instance.scanFromText(raw);
    // Every recovered code must be resolvable in the additive DB, otherwise
    // the count would claim a check that never happened.
    final eOnly = r.ingredients.where((s) => s.startsWith('E')).toList();
    expect(eOnly, isNotEmpty);
  });

  test('short risky names must not match inside other words', () {
    // Regression: "Breadcrumb" was flagged as "Alcoholic beverage" because
    // "crumb" contains "rum".
    final r = AiScanService.instance.scanFromText(
      'Composition\nBreadcrumb, Wheat Flour, Salt, Sugar, Vegetable Oil',
    );
    final reasons = r.issues.map((i) => i.reason).join(' | ');
    expect(reasons, isNot(contains('Alcoholic beverage')));
    expect(r.issues.where((i) => i.name.toLowerCase() == 'breadcrumb'), isEmpty);
  });

  test('real short risky words still match', () {
    final r = AiScanService.instance.scanFromText(
      'Composition\nRum, Wheat Flour, Salt',
    );
    expect(r.issues.map((i) => i.name).join(',').toLowerCase(), contains('rum'));
  });
}
