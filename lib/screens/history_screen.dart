import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/history_store.dart';
import 'result_screen.dart';

/// Layar Riwayat (FR-08): daftar scan lokal, tap untuk detail, geser untuk hapus.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = HistoryStore.instance.all();
    final filtered = _query.isEmpty
        ? all
        : all.where((r) {
            final q = _query.toLowerCase();
            final name = (r.productName ?? '').toLowerCase();
            final ingredients = r.issues.map((i) => i.name.toLowerCase()).join(' ');
            return name.contains(q) || ingredients.contains(q);
          }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F3),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Riwayat Pindai',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFFE5E2D8)),
                    ),
                    child: const Text(
                      '📱 Lokal',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF5C6B62)),
                    ),
                  ),
                ],
              ),
            ),

            // search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Cari produk atau bahan…',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9AA39C)),
                  prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF9AA39C)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: Color(0xFFE5E2D8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: Color(0xFFE5E2D8)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada riwayat scan.\nPindai komposisi pertamamu!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: Color(0xFF5C6B62), height: 1.6),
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
                              color: const Color(0xFFB91C1C),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.delete_outline, color: Colors.white),
                          ),
                          onDismissed: (_) {
                            HistoryStore.instance.remove(r);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Riwayat dihapus'), duration: Duration(seconds: 1)),
                            );
                            setState(() {});
                          },
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ResultScreen(result: r)),
                            ),
                            child: _HistoryCard(result: r),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.result});

  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final thumbColors = const [
      Color(0xFFFDF0E2),
      Color(0xFFFDE8E8),
      Color(0xFFE7F4EC),
      Color(0xFFFEF3C7),
      Color(0xFFE8EEF7),
    ];
    final thumb = thumbColors[r.timestamp.minute % thumbColors.length];

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E2D8)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: thumb, borderRadius: BorderRadius.circular(11)),
            child: const Center(child: Text('🍬', style: TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.productName ?? 'Produk tanpa nama',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF14231B)),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${_relativeTime(r.timestamp)} · ${r.isOnDevicePath ? "On-device" : "Cloud"}',
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF5C6B62)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: r.statusBg(),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              r.statusLabel(),
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: r.statusColor(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _relativeTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inMinutes < 1) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'kemarin';
    return '${diff.inDays} hari lalu';
  }
}