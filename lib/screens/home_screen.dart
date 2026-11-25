import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/history_store.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import '../widgets/scan_tile.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'result_screen.dart';

/// Beranda (mockup screen 1) — CTA tunggal + status jalur + terakhir dipindai.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ScanResult> _recent = [];
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final all = await HistoryStore.instance.load();
    if (!mounted) return;
    setState(() {
      _recent = all.take(2).toList();
      _total = all.length;
    });
  }

  Future<void> _openScanner() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            _topBar(),
            _header(),
            const SizedBox(height: 12),
            _greeting(),
            const SizedBox(height: 14),
            _scanCta(),
            const SizedBox(height: 12),
            _aiPathCard(),
            const SizedBox(height: 12),
            _recentSection(),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: disclaimer(
                'HalalScan adalah alat skrining awal, bukan penentu status halal. '
                'Cek sertifikasi resmi BPJPH untuk kepastian.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- status bar palsu (09.41 · 5G ▂▄▆) ----
  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('09.41',
                style: tx(size: 10.5, weight: FontWeight.w600, color: Tok.muted2)),
            Text('5G ▂▄▆',
                style: tx(size: 10.5, weight: FontWeight.w600, color: Tok.muted2)),
          ],
        ),
      );

  // ---- logo + chip offline ----
  Widget _header() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 25,
                  height: 25,
                  decoration: BoxDecoration(
                    gradient: Tok.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text('✓',
                      style: tx(
                          size: 14,
                          weight: FontWeight.w800,
                          color: Colors.white)),
                ),
                const SizedBox(width: 7),
                Text('HalalScan',
                    style:
                        tx(size: 16.5, weight: FontWeight.w800, color: Tok.ink)),
              ],
            ),
            chip(
              text: '✈ Offline — tetap bisa',
              bg: const Color(0xFFFFF7E6),
              fg: const Color(0xFF92600A),
              border: Tok.amberBorder,
            ),
          ],
        ),
      );

  // ---- greeting ----
  Widget _greeting() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Assalamu’alaikum 👋',
                style: tx(size: 12, color: Tok.mut, height: 1.5)),
            const SizedBox(height: 2),
            Text('Mau cek produk apa hari ini?',
                style: tx(size: 13.5, weight: FontWeight.w700, color: Tok.ink)),
          ],
        ),
      );

  // ---- CTA scan (emerald gradient) ----
  Widget _scanCta() => GestureDetector(
        onTap: _openScanner,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
          decoration: BoxDecoration(
            gradient: Tok.gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Tok.emDeep.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: const Text('📷', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(height: 8),
              Text('PINDAI KOMPOSISI',
                  style: tx(
                      size: 16.5,
                      weight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.3)),
              const SizedBox(height: 3),
              Text('foto daftar bahan di kemasan',
                  style: tx(
                      size: 11,
                      color: Colors.white.withValues(alpha: 0.82))),
            ],
          ),
        ),
      );

  // ---- jalur AI aktif ----
  Widget _aiPathCard() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionLbl('Jalur AI aktif'),
              const SizedBox(height: 6),
              _pathRow('🟢 On-device', 'SIAP · OFFLINE'),
              const SizedBox(height: 5),
              _pathRow('☁️ Deep-check', 'MENUNGGU INTERNET'),
            ],
          ),
        ),
      );

  Widget _pathRow(String label, String badge) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: tx(size: 12.5, color: Tok.ink)),
          chip(text: badge, bg: Tok.pathBg, fg: Tok.mut, fontSize: 9.5),
        ],
      );

  // ---- terakhir dipindai ----
  Widget _recentSection() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                sectionLbl('Terakhir dipindai'),
                if (_total > 2)
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const HistoryScreenRoute()),
                    ),
                    child: Text('Lihat semua',
                        style: tx(
                            size: 10.5,
                            weight: FontWeight.w700,
                            color: Tok.em)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (_recent.isEmpty)
              card(
                child: Text(
                  'Belum ada riwayat. Mulai dengan PINDAI KOMPOSISI di atas.',
                  style: tx(size: 11.5, color: Tok.mut),
                ),
              )
            else
              ..._recent.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ScanTile(
                      result: r,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => ResultScreen(result: r)),
                      ),
                    ),
                  )),
          ],
        ),
      );
}

/// Route terpisah biar tidak circular dengan AppShell.
class HistoryScreenRoute extends StatelessWidget {
  const HistoryScreenRoute({super.key});

  @override
  Widget build(BuildContext context) => const HistoryScreen();
}
