import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/history_store.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'result_screen.dart';

// Top-level color tokens (dipakai di build() dan widget helper).
const cInk = Color(0xFF14231B);
const cMut = Color(0xFF5C6B62);
const cLine = Color(0xFFE5E2D8);
const cCream = Color(0xFFF8F7F3);
const cAmber = Color(0xFFB45309);
const cAmberBg = Color(0xFFFEF3C7);
const cGreen = Color(0xFF15803D);
const cGreenBg = Color(0xFFE3F6E9);
const cRed = Color(0xFFB91C1C);
const cRedBg = Color(0xFFFDE8E8);
const cEmerald = Color(0xFF0C6B44);
const cEmeraldDeep = Color(0xFF084C31);
const cPathBg = Color(0xFFEFF1EC);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ScanResult> _recent = [];
  int _total = 0;
  int _needReview = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final all = await HistoryStore.instance.load();
    final review = all
        .where((r) => r.status != ScanStatus.aman || r.perluCloud)
        .length;
    if (!mounted) return;
    setState(() {
      _recent = all.take(2).toList();
      _total = all.length;
      _needReview = review;
    });
  }

  Future<void> _openScanner() async {
    final path = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
    if (path != null) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cCream,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _topBar(),
              _header(),
              const SizedBox(height: 12),
              _greeting(),
              const SizedBox(height: 14),
              _scanCta(),
              const SizedBox(height: 14),
              _statsCard(),
              const SizedBox(height: 14),
              _aiPathCard(),
              const SizedBox(height: 14),
              _recentSection(),
              const SizedBox(height: 14),
              _disclaimer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('HalalScan', style: TextStyle(fontSize: 13, color: cMut)),
            Text('5G ▂▄▆', style: TextStyle(fontSize: 11, color: cMut)),
          ],
        ),
      );

  Widget _header() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E7A4F), cEmeraldDeep],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                const Text(
                  'HalalScan',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800, color: cInk),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E6),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFF0D9A8)),
              ),
              child: const Text(
                '✈ Offline — tetap bisa',
                style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w700, color: cAmber),
              ),
            ),
          ],
        ),
      );

  Widget _greeting() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Assalamu’alaikum 👋',
                style: TextStyle(fontSize: 12, color: cMut)),
            SizedBox(height: 2),
            Text(
              'Mau cek produk apa hari ini?',
              style: TextStyle(
                  fontSize: 14, color: cInk, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );

  Widget _scanCta() => GestureDetector(
        onTap: _openScanner,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E7A4F), cEmeraldDeep],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: cEmerald.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 8),
              const Text(
                'PINDAI KOMPOSISI',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white),
              ),
              const SizedBox(height: 3),
              Text(
                'foto daftar bahan di kemasan',
                style: TextStyle(
                    fontSize: 11, color: Colors.white.withValues(alpha: 0.82)),
              ),
            ],
          ),
        ),
      );

  Widget _statsCard() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: _statBox('$_total', 'produk dipindai'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statBox('$_needReview', 'perlu ditinjau'),
            ),
          ],
        ),
      );

  Widget _statBox(String value, String label) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: cEmerald)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10.5, color: cMut)),
          ],
        ),
      );

  Widget _aiPathCard() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'JALUR AI AKTIF',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: cMut,
              ),
            ),
            SizedBox(height: 8),
            _PillRow('🟢 On-device', 'SIAP · OFFLINE',
                backgroundColor: cPathBg, textColor: cMut),
            SizedBox(height: 6),
            _PillRow('☁️ Deep-check', 'MENUNGGU INTERNET',
                backgroundColor: cPathBg, textColor: cMut),
          ],
        ),
      );

  Widget _recentSection() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Terakhir dipindai',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: cMut,
                  ),
                ),
                if (_total > 2)
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const HistoryScreen()));
                    },
                    child: const Text('Lihat semua',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: cEmerald)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_recent.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cLine),
                ),
                child: const Text(
                  'Belum ada riwayat. Mulai dengan PINDAI.',
                  style: TextStyle(fontSize: 11.5, color: cMut),
                ),
              )
            else
              ..._recent.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ScanItem(result: r),
                  )),
          ],
        ),
      );

  Widget _disclaimer() => Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.only(top: 8),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFD8D4C6))),
        ),
        child: const Text(
          'HalalScan adalah alat skrining awal, bukan penentu status halal. '
          'Cek sertifikasi resmi BPJPH untuk kepastian.',
          style: TextStyle(fontSize: 9.5, color: cMut, height: 1.45),
        ),
      );
}

/// Baris label + badge status jalur AI.
class _PillRow extends StatelessWidget {
  const _PillRow(
    this.label,
    this.sub, {
    this.backgroundColor = Colors.grey,
    this.textColor = Colors.black,
  });

  final String label;
  final String sub;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: cInk),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            sub,
            style: TextStyle(
                fontSize: 9.5, fontWeight: FontWeight.w800, color: textColor),
          ),
        ),
      ],
    );
  }
}

/// Baris ringkasan hasil scan (dipakai di Beranda & Riwayat).
class _ScanItem extends StatelessWidget {
  const _ScanItem({required this.result});

  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final path =
        result.isOnDevicePath ? 'On-device' : 'On-device + Cloud';
    final meta =
        '${_relTime(result.timestamp)} · $path';
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cLine),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: result.statusBg(),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(
                  _emojiFor(result.status),
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.productName ?? 'Produk tanpa nama',
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: cInk),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(meta,
                      style:
                          const TextStyle(fontSize: 10.5, color: cMut)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: result.statusBg(),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                result.statusLabel(),
                style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: result.statusColor()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _emojiFor(ScanStatus s) {
    switch (s) {
      case ScanStatus.aman:
        return '🟢';
      case ScanStatus.cekLanjut:
        return '🟡';
      case ScanStatus.berisiko:
        return '🔴';
    }
  }

  String _relTime(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'baru saja';
    if (d.inMinutes < 60) return '${d.inMinutes} mnt lalu';
    if (d.inHours < 24) return '${d.inHours} jam lalu';
    return '${d.inDays} hari lalu';
  }
}