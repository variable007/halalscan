import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/clock.dart';
import '../services/history_store.dart';
import '../services/l10n.dart';
import '../theme/ui.dart';
import 'v2/v2_history_card.dart';
import 'v2/v2_history_empty.dart';
import 'v2/v2_history_sheet.dart';
import 'v2/v2_history_skeleton.dart';
import 'v2/v2_history_summary.dart';
import 'v2/v2_tokens.dart';

/// History screen (mockup `halalscan-history-ui-fix.html`).
/// Three explicit states: Loading (skeleton) | Empty (hero + CTA) | Content
/// (summary + search + chips + grouped cards). Summary and filters are never
/// rendered while empty.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.onScan});

  /// Jump to the Scan tab from the empty-state CTA.
  final VoidCallback? onScan;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  ScanStatus? _filter;
  bool _loading = true;
  bool _clearArmed = false;
  int? _freshStamp;

  @override
  void initState() {
    super.initState();
    // The store is updated from other screens (scan pipeline, rename, undo);
    // history is an IndexedStack tab and is never rebuilt automatically.
    HistoryStore.instance.addListener(_onStoreChanged);
    _load();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    await HistoryStore.instance.load();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    HistoryStore.instance.removeListener(_onStoreChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ScanResult> get _all => HistoryStore.instance.all();

  List<ScanResult> _visible(List<ScanResult> all) => all.where((r) {
        if (_filter != null && r.status != _filter) return false;
        if (_query.isEmpty) return true;
        final q = _query.toLowerCase();
        final name = (r.productName ?? '').toLowerCase();
        final ing = (r.rawText ?? '').toLowerCase();
        final flags = r.issues.map((i) => '${i.name} ${i.reason}').join(' ');
        return name.contains(q) ||
            ing.contains(q) ||
            flags.toLowerCase().contains(q);
      }).toList();

  Future<void> _delete(ScanResult r) async {
    final idx = _all.indexOf(r);
    await HistoryStore.instance.remove(r);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('history.deleted')),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await HistoryStore.instance.insertAt(r, idx);
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  Future<void> _clearAll() async {
    if (!_clearArmed) {
      setState(() => _clearArmed = true);
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _clearArmed) setState(() => _clearArmed = false);
      });
      return;
    }
    final backup = List<ScanResult>.from(_all);
    setState(() => _clearArmed = false);
    await HistoryStore.instance.clear();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('History cleared'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            for (final r in backup.reversed) {
              await HistoryStore.instance.insertAt(r, 0);
            }
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    final visible = _visible(all);

    return Scaffold(
      backgroundColor: V2.page,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(all.isEmpty),
            if (_loading)
              const Expanded(child: SingleChildScrollView(
                child: V2HistorySkeleton(),
              ))
            else if (all.isEmpty)
              Expanded(child: V2HistoryEmpty(onScan: widget.onScan ?? () {}))
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: V2HistorySummary(scans: all),
              ),
              _searchBar(),
              _chips(all),
              const SizedBox(height: 2),
              Expanded(child: _list(visible, all)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header(bool empty) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
        child: Row(
          children: [
            Text(t('history.title'),
                style: tx(size: 27, weight: FontWeight.w800, color: V2.ink)),
            const Spacer(),
            if (!empty)
              GestureDetector(
                onTap: _clearAll,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 40,
                  padding:
                      EdgeInsets.symmetric(horizontal: _clearArmed ? 12 : 0),
                  width: _clearArmed ? null : 40,
                  decoration: BoxDecoration(
                    color: _clearArmed ? V2.riskyBg : V2.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: _clearArmed
                            ? const Color(0xFFF3C1C1)
                            : V2.line),
                  ),
                  alignment: Alignment.center,
                  child: _clearArmed
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                size: 15, color: V2.riskyInk),
                            const SizedBox(width: 6),
                            Text('Tap again',
                                style: tx(
                                    size: 12,
                                    weight: FontWeight.w700,
                                    color: V2.riskyInk)),
                          ],
                        )
                      : const Icon(Icons.delete_outline,
                          size: 19, color: Color(0xFF54655A)),
                ),
              ),
          ],
        ),
      );

  Widget _searchBar() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: V2.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: V2.line),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded,
                  size: 18, color: Color(0xFF7B8A80)),
              const SizedBox(width: 9),
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v.trim()),
                  style: tx(size: 14.5, color: V2.ink),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'Search products or ingredients…',
                    hintStyle:
                        tx(size: 14, color: const Color(0xFF93A399)),
                  ),
                ),
              ),
              if (_query.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                  child: const Icon(Icons.close_rounded,
                      size: 18, color: Color(0xFF93A399)),
                ),
            ],
          ),
        ),
      );

  Widget _chips(List<ScanResult> all) {
    final nSafe = all.where((r) => r.status == ScanStatus.aman).length;
    final nCheck = all.where((r) => r.status == ScanStatus.cekLanjut).length;
    final nRisky = all.where((r) => r.status == ScanStatus.berisiko).length;

    Widget chip(String label, int n, ScanStatus? status, Color activeBg) {
      final active = _filter == status;
      return GestureDetector(
        onTap: () => setState(() => _filter = status),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: active ? activeBg : V2.card,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: active ? activeBg : V2.line),
          ),
          alignment: Alignment.center,
          child: Text.rich(
            TextSpan(
              text: '$label ',
              style: tx(
                  size: 13.5,
                  weight: FontWeight.w600,
                  color: active ? Colors.white : const Color(0xFF54655A)),
              children: [
                TextSpan(
                  text: '$n',
                  style: tx(
                      size: 13.5,
                      weight: FontWeight.w800,
                      color: active ? Colors.white : const Color(0xFF54655A)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 2),
      child: Row(
        children: [
          chip('All', all.length, null, const Color(0xFF264433)),
          const SizedBox(width: 8),
          chip(t('history.filterSafe'), nSafe, ScanStatus.aman, V2.greenSolid),
          const SizedBox(width: 8),
          chip(t('history.filterCheck'), nCheck, ScanStatus.cekLanjut,
              const Color(0xFF8A5F07)),
          const SizedBox(width: 8),
          chip(t('history.filterRisky'), nRisky, ScanStatus.berisiko,
              const Color(0xFFB03030)),
        ],
      ),
    );
  }

  Widget _list(List<ScanResult> visible, List<ScanResult> all) {
    if (visible.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F4EC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.search_off_rounded,
                    size: 30, color: V2.greenSolid),
              ),
              const SizedBox(height: 14),
              Text('Nothing matches',
                  style: tx(
                      size: 16.5, weight: FontWeight.w800, color: V2.ink)),
              const SizedBox(height: 6),
              Text(
                'No scans match this filter or search. '
                'Try a different keyword or verdict.',
                textAlign: TextAlign.center,
                style: tx(size: 13.5, color: V2.inkSoft, height: 1.55),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  _searchCtrl.clear();
                  setState(() {
                    _query = '';
                    _filter = null;
                  });
                },
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: V2.greenSolid,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text('Show all scans',
                      style: tx(
                          size: 14,
                          weight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final groups = _group(visible);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      itemCount: groups.length,
      itemBuilder: (context, gi) {
        final g = groups[gi];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 10),
              child: Row(
                children: [
                  Text(g.label.toUpperCase(),
                      style: tx(
                          size: 11.5,
                          weight: FontWeight.w800,
                          color: const Color(0xFF77877C),
                          letterSpacing: 1.2)),
                  const Spacer(),
                  Text('${g.items.length} '
                      '${g.items.length == 1 ? 'scan' : 'scans'}',
                      style: tx(
                          size: 11.5,
                          weight: FontWeight.w600,
                          color: const Color(0xFF9DB0A3))),
                ],
              ),
            ),
            ...g.items.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: V2HistoryCard(
                  result: r,
                  fresh: _freshStamp == r.timestamp.millisecondsSinceEpoch,
                  onTap: () => V2HistorySheet.show(
                    context,
                    result: r,
                    onDelete: () => _delete(r),
                    onRename: (name) async {
                      await HistoryStore.instance.rename(r.timestamp, name);
                      if (mounted) setState(() {});
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<_Group> _group(List<ScanResult> items) {
    final now = AppClock.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final t = <ScanResult>[];
    final y = <ScanResult>[];
    final older = <ScanResult>[];
    for (final r in items) {
      final d = DateTime(r.timestamp.year, r.timestamp.month, r.timestamp.day);
      if (d == today) {
        t.add(r);
      } else if (d == yesterday) {
        y.add(r);
      } else {
        older.add(r);
      }
    }
    return [
      if (t.isNotEmpty) _Group('Today', t),
      if (y.isNotEmpty) _Group('Yesterday', y),
      if (older.isNotEmpty) _Group('Earlier', older),
    ];
  }
}

class _Group {
  final String label;
  final List<ScanResult> items;
  _Group(this.label, this.items);
}
