import 'package:flutter/material.dart';

import '../../models/scan_result.dart';
import '../../services/clock.dart';
import '../../services/l10n.dart';
import '../../theme/tok.dart';
import '../../theme/ui.dart';
import '../../widgets/scan_tile.dart' show StatusPill;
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
              child: Text(_emoji(r), style: const TextStyle(fontSize: 21)),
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
            Flexible(child: StatusPill(status: r.status)),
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

  String _emoji(ScanResult r) {
    final name = (r.productName ?? '').toLowerCase();
    if (name.contains('mie') || name.contains('ramen') || name.contains('noodle')) {
      return '🍜';
    }
    if (name.contains('gummy') || name.contains('permen')) return '🍬';
    if (name.contains('rumput laut') || name.contains('keripik')) return '🍘';
    if (name.contains('wafer') || name.contains('cokelat')) return '🍫';
    if (name.contains('pie') || name.contains('biskuit') || name.contains('cookie')) {
      return '🍪';
    }
    if (name.contains('susu')) return '🥛';
    if (name.contains('jus') || name.contains('minum')) return '🧃';
    return '🍪';
  }
}
