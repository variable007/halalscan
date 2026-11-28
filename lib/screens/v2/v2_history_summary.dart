import 'package:flutter/material.dart';

import '../../models/scan_result.dart';
import '../../services/l10n.dart';
import '../../theme/ui.dart';
import 'v2_tokens.dart';

/// Summary card above the history list: total scans + proportional
/// Safe/Check/Risky bar with a legend. Hidden entirely when empty.
class V2HistorySummary extends StatelessWidget {
  const V2HistorySummary({super.key, required this.scans});

  final List<ScanResult> scans;

  @override
  Widget build(BuildContext context) {
    final total = scans.length;
    final safe = scans.where((r) => r.status == ScanStatus.aman).length;
    final check = scans.where((r) => r.status == ScanStatus.cekLanjut).length;
    final risky = scans.where((r) => r.status == ScanStatus.berisiko).length;

    double pct(int n) => total == 0 ? 0 : n / total;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: V2.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: V2.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$total',
                  style: tx(size: 20, weight: FontWeight.w800, color: V2.ink)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  total == 1
                      ? 'scan saved on this device'
                      : 'scans saved on this device',
                  style: tx(
                      size: 12.5, weight: FontWeight.w600, color: V2.inkSoft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 7,
              child: Row(
                children: [
                  if (safe > 0)
                    Expanded(
                      flex: (pct(safe) * 1000).round(),
                      child: Container(color: V2.segSafe),
                    ),
                  if (check > 0)
                    Expanded(
                      flex: (pct(check) * 1000).round(),
                      child: Container(color: V2.segCheck),
                    ),
                  if (risky > 0)
                    Expanded(
                      flex: (pct(risky) * 1000).round(),
                      child: Container(color: V2.segRisky),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _legend(V2.segSafe, t('history.filterSafe'), safe),
              _legend(V2.segCheck, t('history.filterCheck'), check),
              _legend(V2.segRisky, t('history.filterRisky'), risky),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color c, String label, int n) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
                color: c, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 5),
          Text('$label · ',
              style: tx(
                  size: 11.5, weight: FontWeight.w700, color: V2.inkSoft)),
          Text('$n',
              style: tx(
                  size: 11.5, weight: FontWeight.w800, color: V2.inkSoft)),
        ],
      );
}
