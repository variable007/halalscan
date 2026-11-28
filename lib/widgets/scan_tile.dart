import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/clock.dart';
import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// Baris hasil pindai — dipakai Beranda & Riwayat.
/// Referensi: kartu putih, thumb rounded, nama produk bold, subline
/// "10.24 · Korea Selatan", pill status kanan, chevron.
class ScanTile extends StatelessWidget {
  const ScanTile({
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Tok.radiusSm),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Tok.card,
            borderRadius: BorderRadius.circular(Tok.radiusSm),
            border: Border.all(color: Tok.line),
          ),
          child: Row(
            children: [
              // thumb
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
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      r.productName ?? t('result.noName'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tx(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: Tok.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _subline(r),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tx(size: 11, color: Tok.inkMute),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Flexible so a long pill label never overflows the Row
              // at large text scales.
              Flexible(child: StatusPill(status: r.status)),
              if (!hideChevron) ...[
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right,
                    size: 18, color: Tok.inkMute),
              ],
            ],
          ),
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
    final t = (r.productName ?? '').toLowerCase();
    if (t.contains('mie') || t.contains('ramen') || t.contains('noodle')) {
      return '🍜';
    }
    if (t.contains('gummy') || t.contains('permen')) return '🍬';
    if (t.contains('rumput laut') || t.contains('keripik')) return '🍘';
    if (t.contains('wafer') || t.contains('cokelat')) return '🍫';
    if (t.contains('pie') || t.contains('biskuit') || t.contains('cookie')) {
      return '🍪';
    }
    if (t.contains('susu')) return '🥛';
    if (t.contains('jus') || t.contains('minum')) return '🧃';
    return '🍪';
  }
}

/// Pill status — AMAN / CEK LANJUT / BERISIKO
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.big = false});

  final ScanStatus status;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      ScanStatus.aman => (Tok.safeSoft, Tok.safe, t('status.aman')),
      ScanStatus.cekLanjut => (Tok.warnSoft, Tok.warnInk, t('status.cekLanjut')),
      ScanStatus.berisiko => (Tok.dangerSoft, Tok.danger, t('status.berisiko')),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: big ? 12 : 9,
        vertical: big ? 7 : 5,
      ),
      constraints: const BoxConstraints(maxWidth: 110),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: tx(
            size: big ? 11.5 : 10,
            weight: FontWeight.w800,
            color: fg,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
