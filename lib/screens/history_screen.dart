import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/history_store.dart';
import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import '../widgets/scan_tile.dart';
import 'result_screen.dart';

/// Riwayat — sesuai referensi:
/// header "Riwayat" besar, search bar, tab filter (Aman/Cek Lanjut/Berisiko),
/// group "HARI INI" / "MINGGU INI" + tile.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _query = '';
  ScanStatus? _filter;

  @override
  void initState() {
    super.initState();
    HistoryStore.instance.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = HistoryStore.instance.all();
    final filtered = all.where((r) {
      if (_filter != null && r.status != _filter) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      final name = (r.productName ?? '').toLowerCase();
      final ingredients =
          r.issues.map((i) => i.name.toLowerCase()).join(' ');
      return name.contains(q) || ingredients.contains(q);
    }).toList();

    final groups = _groupByDay(filtered);

    return Scaffold(
      backgroundColor: Tok.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(Tok.pad, 14, Tok.pad, 0),
              child: Text(t('history.title'),
                  style:
                      tx(size: 22, weight: FontWeight.w800, color: Tok.ink)),
            ),
            const SizedBox(height: 12),
            _searchField(),
            const SizedBox(height: 10),
            _filterTabs(all),
            const SizedBox(height: 4),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.history_rounded,
                              size: 42, color: Tok.inkMute),
                          const SizedBox(height: 10),
                          Text(t('history.emptyTitle'),
                              style: tx(size: 14, weight: FontWeight.w700,
                                  color: Tok.ink)),
                          const SizedBox(height: 3),
                          Text(t('history.emptySub'),
                              style: tx(size: 11.5, color: Tok.inkMute)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                          Tok.pad, 4, Tok.pad, 20),
                      itemCount: groups.length,
                      itemBuilder: (context, gi) {
                        final g = groups[gi];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 12, bottom: 8),
                              child: Text(g.label,
                                  style: lblStyle(color: Tok.inkMute)),
                            ),
                            ...g.items.map((r) => Padding(
                                  padding: const EdgeInsets.only(bottom: 9),
                                  child: Dismissible(
                                    key: ValueKey(
                                        r.timestamp.toIso8601String()),
                                    direction:
                                        DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(
                                          right: 16),
                                      decoration: BoxDecoration(
                                        color: Tok.danger,
                                        borderRadius:
                                            BorderRadius.circular(
                                                Tok.radiusSm),
                                      ),
                                      child: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.white),
                                    ),
                                    onDismissed: (_) {
                                      HistoryStore.instance.remove(r);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content:
                                                Text(t('history.deleted')),
                                            duration: const Duration(
                                                seconds: 1)),
                                      );
                                      setState(() {});
                                    },
                                    child: ScanTile(
                                      result: r,
                                      onTap: () =>
                                          Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                ResultScreen(result: r)),
                                      ),
                                    ),
                                  ),
                                )),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchField() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Tok.pad),
        child: Container(
          decoration: BoxDecoration(
            color: Tok.card,
            borderRadius: BorderRadius.circular(Tok.radiusSm),
            border: Border.all(color: Tok.line),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const Icon(Icons.search, size: 18, color: Tok.inkMute),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: tx(size: 13, color: Tok.ink),
                  decoration: InputDecoration(
                    hintText: t('history.searchHint'),
                    hintStyle: tx(size: 12.5, color: Tok.inkMute),
                    border: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _filterTabs(List<ScanResult> all) {
    final nAman = all.where((r) => r.status == ScanStatus.aman).length;
    final nCek =
        all.where((r) => r.status == ScanStatus.cekLanjut).length;
    final nBeri =
        all.where((r) => r.status == ScanStatus.berisiko).length;

    Widget tab(String label, int count, ScanStatus? status) {
      final active = _filter == status;
      final color = switch (status) {
        ScanStatus.aman => Tok.safe,
        ScanStatus.cekLanjut => Tok.warnInk,
        ScanStatus.berisiko => Tok.danger,
        null => Tok.ink,
      };
      return GestureDetector(
        onTap: () => setState(() => _filter = status),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.12) : Tok.card,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: active ? color.withValues(alpha: 0.4) : Tok.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: tx(
                      size: 11.5,
                      weight: active ? FontWeight.w800 : FontWeight.w600,
                      color: active ? color : Tok.inkMute)),
              const SizedBox(width: 5),
              Text('$count',
                  style: tx(
                      size: 10.5,
                      weight: FontWeight.w800,
                      color: active ? color : Tok.inkMute)),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Tok.pad),
      child: Row(
        children: [
          tab(t('history.filterAll'), all.length, null),
          const SizedBox(width: 8),
          tab(t('history.filterSafe'), nAman, ScanStatus.aman),
          const SizedBox(width: 8),
          tab(t('history.filterCheck'), nCek, ScanStatus.cekLanjut),
          const SizedBox(width: 8),
          tab(t('history.filterRisky'), nBeri, ScanStatus.berisiko),
        ],
      ),
    );
  }
}

class _Group {
  final String label;
  final List<ScanResult> items;
  _Group(this.label, this.items);
}

List<_Group> _groupByDay(List<ScanResult> items) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final weekAgo = today.subtract(const Duration(days: 7));

  final todayItems = <ScanResult>[];
  final weekItems = <ScanResult>[];
  final older = <ScanResult>[];

  for (final r in items) {
    final d = DateTime(r.timestamp.year, r.timestamp.month, r.timestamp.day);
    if (d == today) {
      todayItems.add(r);
    } else if (d.isAfter(weekAgo)) {
      weekItems.add(r);
    } else {
      older.add(r);
    }
  }

  final groups = <_Group>[];
  if (todayItems.isNotEmpty) groups.add(_Group(t('history.today'), todayItems));
  if (weekItems.isNotEmpty) groups.add(_Group(t('history.week'), weekItems));
  if (older.isNotEmpty) groups.add(_Group(t('history.older'), older));
  return groups;
}
