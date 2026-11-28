import 'package:flutter/material.dart';

import '../models/scan_result.dart';

/// Category icon for a scan result — ONE source for every surface.
///
/// Home Recent, History and Analysis Result all render the same scan, so a
/// single glyph function keeps them from drifting apart (they did: Recent used
/// emoji, History and Result used different Material icons).
IconData scanCategoryIcon(ScanResult r) {
  final n = (r.productName ?? '').toLowerCase();
  if (n.contains('noodle') || n.contains('ramen') || n.contains('mi ')) {
    return Icons.ramen_dining;
  }
  if (n.contains('milk') || n.contains('drink') || n.contains('susu') ||
      n.contains('jus') || n.contains('teh') || n.contains('minum')) {
    return Icons.local_drink_outlined;
  }
  if (n.contains('chip') || n.contains('snack') || n.contains('keripik')) {
    return Icons.lunch_dining;
  }
  if (n.contains('candy') || n.contains('permen') || n.contains('gummy')) {
    return Icons.cake_outlined;
  }
  if (n.contains('biscuit') ||
      n.contains('cookie') ||
      n.contains('pie') ||
      n.contains('biskuit') ||
      n.contains('wafer') ||
      n.contains('cokelat')) {
    return Icons.cookie_outlined;
  }
  return Icons.label_outline_rounded;
}
