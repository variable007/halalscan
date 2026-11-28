import 'package:flutter/material.dart';

import '../../models/scan_result.dart';
import '../../services/clock.dart';
import '../../services/l10n.dart';
import '../../theme/tok.dart';
import '../../theme/ui.dart';
import '../../widgets/scan_tile.dart' show StatusPill;
import 'v2_history_card.dart';
import 'v2_tokens.dart';

/// Baris hasil pindai — Home v2 mockup style.
/// Kartu putih radius 20, thumb rounded 12, nama bold 14.5,
/// subline "18.12 · Indonesia", pill status, chevron #B9C9BE.
class ScanTileV2 extends StatelessWidget {
  const ScanTileV2({
    super.key,
    required this.result,
    this.onTap,
    this.hideChevron = false,
    this.showCountry = true,
  });

  final ScanResult result;
  final VoidCallback? onTap;
  final bool hideChevron;
  final bool showCountry;

  @override
  Widget build(BuildContext context) {
    final r = result;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: V2.card,
          borderRadius: BorderRadius.circular(V2.radius),
          border: Border.all(color: V2.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0B103C26),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _thumbBg(r),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              // Same category icon as the History card: the two lists show the
              // same scan, so they must show the same glyph.
              child: Icon(V2HistoryCard.categoryIconOf(r), size: 22, color: _fg(r)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    r.productName ?? t('result.noName'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tx(size: 14.5, weight: FontWeight.w700,
                        color: V2.ink, height: 1.3),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _subline(r),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tx(size: 12.5, weight: FontWeight.w500,
                        color: V2.inkSoft),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            // Spacer pushes the pill to the trailing edge: with a short title
            // a bare Flexible lets it drift toward the middle.
            const Spacer(),
            StatusPill(status: r.status),
            if (!hideChevron) ...[
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, size: 19, color: V2.chevSoft),
            ],
          ],
        ),
      ),
    );
  }

  String _subline(ScanResult r) {
    final t = _clock(r.timestamp);
    final c = r.country;
    if (showCountry && c != null && c.isNotEmpty) return '$t · $c';
    return t;
  }

  String _clock(DateTime d) {
    final now = AppClock.now();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    final stamp = '$hh:$mm';
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    if (day == today) return stamp;
    if (today.difference(day).inDays == 1) {
      return t.f('history.yesterday', {'t': stamp});
    }
    return '${d.day} ${_month(d.month)}, $stamp';
  }

  String _month(int m) {
    const namesEn = 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec';
    return namesEn.split('|')[m - 1];
  }

  Color _thumbBg(ScanResult r) {
    switch (r.status) {
      case ScanStatus.aman:
        return Tok.safeSoft;
      case ScanStatus.cekLanjut:
        return Tok.warnSoft;
      case ScanStatus.berisiko:
        return Tok.dangerSoft;
    }
  }

  /// Icon tint, identical to the History card so the same scan reads the same
  /// way on both surfaces.
  Color _fg(ScanResult r) {
    switch (r.status) {
      case ScanStatus.aman:
        return Tok.safe;
      case ScanStatus.cekLanjut:
        return Tok.warnInk;
      case ScanStatus.berisiko:
        return Tok.danger;
    }
  }
}
