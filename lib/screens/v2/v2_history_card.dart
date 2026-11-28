import 'package:flutter/material.dart';

import '../../models/scan_result.dart';
import '../../services/l10n.dart';
import '../../theme/ui.dart';
import 'v2_tokens.dart';

/// History card (mockup `.scan-card`): category icon tinted by verdict,
/// product name, verdict badge, time + method meta, and a one-line reason
/// so the user knows WHY without opening anything.
class V2HistoryCard extends StatelessWidget {
  const V2HistoryCard({
    super.key,
    required this.result,
    required this.onTap,
    this.fresh = false,
  });

  final ScanResult result;
  final VoidCallback onTap;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final flagged = result.issues
        .where((i) => i.issueStatus != ScanStatus.aman)
        .toList();
    final (bg, fg) = switch (result.status) {
      ScanStatus.aman => (V2.safeBg, V2.safeInk),
      ScanStatus.cekLanjut => (V2.checkBg, V2.checkInk),
      ScanStatus.berisiko => (V2.riskyBg, V2.riskyInk),
    };

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: V2.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: fresh ? V2.greenSolid : V2.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(_categoryIcon(result), size: 26, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          _title(result),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tx(
                              size: 15,
                              weight: FontWeight.w700,
                              color: V2.ink,
                              height: 1.3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          _verdictLabel(result.status),
                          style: tx(
                              size: 10,
                              weight: FontWeight.w800,
                              color: fg,
                              letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_time(result.timestamp)} · ${_method(result)}',
                    style: tx(
                        size: 12.5,
                        weight: FontWeight.w500,
                        color: V2.inkSoft),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        flagged.isEmpty
                            ? Icons.check_circle_outline_rounded
                            : Icons.flag_outlined,
                        size: 14,
                        color: fg,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _reasonLine(result, flagged),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tx(
                              size: 12.5,
                              weight: FontWeight.w600,
                              color: fg,
                              height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 3, left: 4),
              child: Icon(Icons.chevron_right, size: 19, color: V2.chevSoft),
            ),
          ],
        ),
      ),
    );
  }

  static String _verdictLabel(ScanStatus s) => switch (s) {
        ScanStatus.aman => 'SAFE',
        ScanStatus.cekLanjut => 'CHECK',
        ScanStatus.berisiko => 'RISKY',
      };

  static String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  static String _method(ScanResult r) =>
      r.cloudDone ? 'Deep-check · cloud' : 'On-device · local DB';

  /// Title from the product name; never raw OCR headers. Falls back to a
  /// label title plus a short snippet so two unnamed scans stay distinct.
  static String _title(ScanResult r) {
    final n = (r.productName ?? '').trim();
    if (n.isNotEmpty && !_isOcrHeader(n)) return n;
    return t('result.noName');
  }

  static bool _isOcrHeader(String s) {
    final l = s.toLowerCase().trim();
    return l == 'ingredients:' ||
        l == 'ingredients' ||
        l == 'komposisi:' ||
        l == 'komposisi' ||
        l == 'nutrition facts' ||
        l == 'informasi nilai gizi';
  }

  static String _reasonLine(ScanResult r, List<IngredientIssue> flagged) {
    if (flagged.isEmpty) return 'No flagged ingredients';
    final names = flagged.take(3).map((f) => f.name).join(', ');
    final more = flagged.length > 3 ? ' +${flagged.length - 3} more' : '';
    final verb =
        r.status == ScanStatus.berisiko ? 'Flagged: ' : 'Needs check: ';
    return '$verb$names$more';
  }

  /// Public so the detail sheet renders the same icon as the list card.
  static IconData categoryIconOf(ScanResult r) => _categoryIcon(r);

  static IconData _categoryIcon(ScanResult r) {
    final n = (r.productName ?? '').toLowerCase();
    if (n.contains('noodle') || n.contains('mi ')) return Icons.ramen_dining;
    if (n.contains('milk') || n.contains('drink') || n.contains('teh')) {
      return Icons.local_drink_outlined;
    }
    if (n.contains('chip') || n.contains('snack')) return Icons.lunch_dining;
    if (n.contains('candy') || n.contains('permen')) return Icons.cake_outlined;
    if (n.contains('biscuit') || n.contains('cookie')) {
      return Icons.cookie_outlined;
    }
    return Icons.label_outline_rounded;
  }
}
