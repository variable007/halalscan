import 'package:flutter/material.dart';

import '../../models/scan_result.dart';
import '../../services/clock.dart';
import '../../services/l10n.dart';
import '../../theme/ui.dart';
import 'v2_history_card.dart';
import 'v2_tokens.dart';

/// Bottom sheet opened by tapping a history card. Answers "why this
/// verdict": flagged ingredients with notes, the full OCR text, and scan
/// metadata including which AI path produced the result.
class V2HistorySheet extends StatefulWidget {
  const V2HistorySheet({
    super.key,
    required this.result,
    required this.onDelete,
    required this.onRename,
  });

  final ScanResult result;
  final VoidCallback onDelete;

  /// Called with the new (possibly empty) name. The caller persists it.
  final ValueChanged<String> onRename;

  static Future<void> show(
    BuildContext context, {
    required ScanResult result,
    required VoidCallback onDelete,
    required ValueChanged<String> onRename,
  }) =>
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => V2HistorySheet(
          result: result,
          onDelete: onDelete,
          onRename: onRename,
        ),
      );

  @override
  State<V2HistorySheet> createState() => _V2HistorySheetState();
}

class _V2HistorySheetState extends State<V2HistorySheet> {
  ScanResult get result => widget.result;

  /// Locally applied rename so the sheet reflects it immediately.
  String? _name;

  Future<void> _rename() async {
    final ctrl = TextEditingController(
      text: (_name ?? result.productName ?? '').trim(),
    );
    final entered = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('result.renameTitle'),
            style: tx(size: 16, weight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(hintText: t('result.renameHint')),
              onSubmitted: (v) => Navigator.of(ctx).pop(v),
            ),
            Text(t('result.renameEmpty'),
                style: tx(size: 11, color: V2.inkFaint)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t('result.renameCancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: Text(t('result.rename')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (entered == null) return;
    final clean = entered.trim().replaceAll(RegExp(r'\s+'), ' ');
    setState(() => _name = clean.isEmpty ? null : clean);
    widget.onRename(clean);
  }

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

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scroll) => Container(
        decoration: const BoxDecoration(
          color: V2.card,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 26),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE6DF),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(_icon(result), size: 27, color: fg),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name ?? result.displayTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tx(
                            size: 18,
                            weight: FontWeight.w800,
                            color: V2.ink,
                            height: 1.25),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_dayLabel(result.timestamp)} · '
                        '${_time(result.timestamp)}',
                        style: tx(
                            size: 12.5,
                            weight: FontWeight.w500,
                            color: V2.inkSoft),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    switch (result.status) {
                      ScanStatus.aman => 'SAFE',
                      ScanStatus.cekLanjut => 'CHECK',
                      ScanStatus.berisiko => 'RISKY',
                    },
                    style: tx(
                        size: 10,
                        weight: FontWeight.w800,
                        color: fg,
                        letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _h4('WHY THIS VERDICT'),
            if (flagged.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: V2.safeBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 16, color: V2.safeInk),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'No flagged ingredients found in this label.',
                        style: tx(
                            size: 13,
                            weight: FontWeight.w600,
                            color: V2.safeInk),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...flagged.map(
                (i) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                  decoration: BoxDecoration(
                    color: V2.card,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: V2.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.name,
                                style: tx(
                                    size: 14,
                                    weight: FontWeight.w700,
                                    color: V2.ink)),
                            const SizedBox(height: 2),
                            Text(i.reason,
                                style: tx(
                                    size: 12.5,
                                    color: V2.inkSoft,
                                    height: 1.5)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: i.issueStatus == ScanStatus.berisiko
                              ? V2.riskyBg
                              : V2.checkBg,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          i.issueStatus == ScanStatus.berisiko
                              ? 'FLAGGED'
                              : 'CHECK',
                          style: tx(
                              size: 10,
                              weight: FontWeight.w800,
                              color: i.issueStatus == ScanStatus.berisiko
                                  ? V2.riskyInk
                                  : V2.checkInk,
                              letterSpacing: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if ((result.cloudExplanation ?? '').isNotEmpty) ...[
              _h4('AI DEEP-CHECK'),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F9F6),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: V2.line),
                ),
                child: Text(result.cloudExplanation!,
                    style: tx(size: 12.5, color: V2.ink, height: 1.6)),
              ),
            ],
            if ((result.rawText ?? '').isNotEmpty) ...[
              _h4('LABEL TEXT (OCR)'),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F9F6),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: V2.line),
                ),
                child: Text(result.rawText!,
                    style: tx(size: 12.5, color: V2.ink, height: 1.65)),
              ),
            ],
            _h4('SCAN DETAILS'),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: V2.line),
              ),
              child: Column(
                children: [
                  _metaRow('Scanned at',
                      '${_dayLabel(result.timestamp)}, ${_time(result.timestamp)}'),
                  _metaRow('Checked via',
                      result.cloudDone ? 'Deep-check · cloud' : 'On-device · local DB'),
                  _metaRow('Text recognition quality',
                      '${(result.confidence * 100).round()}%'),
                  _metaRow('Stored', 'On this device only'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onDelete();
                      },
                      icon: const Icon(Icons.delete_outline, size: 17),
                      label: const Text('Delete scan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: V2.riskyInk,
                        side: const BorderSide(color: Color(0xFFF0BCBC)),
                        textStyle: tx(size: 14, weight: FontWeight.w700),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: _rename,
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: Text(t('result.rename')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: V2.greenSolid,
                        side: const BorderSide(color: Color(0xFFBFE3CE)),
                        textStyle: tx(size: 14, weight: FontWeight.w700),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF264433),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  textStyle: tx(size: 14, weight: FontWeight.w700),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13)),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _h4(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(s,
            style: tx(
                size: 12,
                weight: FontWeight.w800,
                color: V2.inkFaint,
                letterSpacing: 1.1)),
      );

  Widget _metaRow(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        child: Row(
          children: [
            Text(k,
                style: tx(
                    size: 13, weight: FontWeight.w600, color: V2.inkSoft)),
            const Spacer(),
            Flexible(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: tx(
                      size: 13, weight: FontWeight.w700, color: V2.ink)),
            ),
          ],
        ),
      );

  static String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static String _dayLabel(DateTime t) {
    final now = AppClock.now();
    final d = DateTime(t.year, t.month, t.day);
    final today = DateTime(now.year, now.month, now.day);
    if (d == today) return 'Today';
    if (d == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return '${t.day}/${t.month}/${t.year}';
  }

  static IconData _icon(ScanResult r) => V2HistoryCard.categoryIconOf(r);
}
