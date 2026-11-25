import 'package:flutter/material.dart';

import '../services/history_store.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import '../widgets/scan_tile.dart';
import 'result_screen.dart';

/// Layar Riwayat (mockup screen 6) — lokal, dengan lencana jalur.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _query = '';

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
    final filtered = _query.isEmpty
        ? all
        : all.where((r) {
            final q = _query.toLowerCase();
            final name = (r.productName ?? '').toLowerCase();
            final ingredients =
                r.issues.map((i) => i.name.toLowerCase()).join(' ');
            return name.contains(q) || ingredients.contains(q);
          }).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Riwayat Pindai',
                    style: tx(size: 14.5, weight: FontWeight.w700, color: Tok.ink)),
                chip(
                  text: '📱 Lokal',
                  bg: Colors.white,
                  fg: Tok.mut,
                  border: Tok.line,
                ),
              ],
            ),
          ),

          // search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: Tok.line),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 16, color: Tok.muted2),
                  const SizedBox(width: 7),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: tx(size: 12, color: Tok.ink),
                      decoration: InputDecoration(
                        hintText: 'Cari produk atau bahan…',
                        hintStyle: tx(size: 12, color: Tok.muted2),
                        border: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'Belum ada riwayat scan.\nPindai komposisi pertamamu!',
                      textAlign: TextAlign.center,
                      style: tx(size: 12.5, color: Tok.mut, height: 1.6),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final r = filtered[i];
                      return Dismissible(
                        key: ValueKey(r.timestamp.toIso8601String()),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: Tok.redT,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.delete_outline,
                              color: Colors.white),
                        ),
                        onDismissed: (_) {
                          HistoryStore.instance.remove(r);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Riwayat dihapus'),
                                duration: Duration(seconds: 1)),
                          );
                          setState(() {});
                        },
                        child: ScanTile(
                          result: r,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => ResultScreen(result: r)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
