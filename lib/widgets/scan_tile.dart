import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// Baris hasil pindai — dipakai Beranda & Riwayat (mockup: .row.card + .thumb + .pill).
class ScanTile extends StatelessWidget {
  const ScanTile({
    super.key,
    required this.result,
    this.onTap,
    this.hideChevron = false,
  });

  final ScanResult result;
  final VoidCallback? onTap;
  final bool hideChevron;

  @override
  Widget build(BuildContext context) {
    final r = result;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Tok.line),
        ),
        child: Row(
          children: [
            // thumb
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _thumbBg(r),
                borderRadius: BorderRadius.circular(11),
              ),
              alignment: Alignment.center,
              child: Text(_emoji(r), style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    r.productName ?? 'Produk tanpa nama',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tx(
                        size: 12.5, weight: FontWeight.w700, color: Tok.ink),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${_relTime(r.timestamp)} · ${_pathLabel(r)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tx(size: 10.5, color: Tok.mut),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            pill(r.statusLabel(), r.status),
          ],
        ),
      ),
    );
  }

  String _pathLabel(ScanResult r) {
    if (r.isOnDevicePath) {
      return r.perluCloud ? 'On-device → Cloud' : 'On-device';
    }
    return 'Cloud';
  }

  Color _thumbBg(ScanResult r) {
    switch (r.status) {
      case ScanStatus.aman:
        return const Color(0xFFE7F4EC);
      case ScanStatus.cekLanjut:
        return const Color(0xFFFEF3C7);
      case ScanStatus.berisiko:
        return const Color(0xFFFDE8E8);
    }
  }

  String _emoji(ScanResult r) {
    final t = (r.productName ?? '').toLowerCase();
    if (t.contains('mie') || t.contains('noodle')) return '🍜';
    if (t.contains('sosis') || t.contains('bacon')) return '🥓';
    if (t.contains('jus') || t.contains('minum')) return '🧃';
    if (t.contains('biskuit') || t.contains('cookie')) return '🍪';
    if (t.contains('kopi')) return '🍫';
    return '🍬';
  }

  String _relTime(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'baru saja';
    if (d.inMinutes < 60) return '${d.inMinutes} mnt lalu';
    if (d.inHours < 24) return 'hari ini';
    if (d.inDays == 1) return 'kemarin';
    return '${d.inDays} hari lalu';
  }
}
