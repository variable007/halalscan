import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/history_store.dart';
import '../services/l10n.dart';
import '../services/user_profile.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import '../widgets/app_logo.dart';
import '../widgets/edu_card.dart';
import '../widgets/scan_tile.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

/// Beranda — sesuai referensi:
/// header hijau (greeting + logo + ikon), CTA hijau besar "PINDAI",
/// stats 2 kolom (Produk dipindai / Perlu dicek), Pindaian terakhir.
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
    if (!mounted) return;
    setState(() {
      _recent = all.take(2).toList();
      _total = all.length;
      _needReview =
          all.where((r) => r.status != ScanStatus.aman || r.perluCloud).length;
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
    return Scaffold(
      backgroundColor: Tok.bg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 14),
            _statsRow(),
            const SizedBox(height: 18),
            _recentSection(),
            const SizedBox(height: 16),
            _eduCard(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Tok.pad),
              child: disclaimer(t('home.disclaimer')),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ---- header hijau ----
  String _greeting() {
    final name = UserProfile.instance.name.trim();
    if (name.isEmpty) return t('home.greetingAnon');
    return t.f('home.greeting', {'name': name});
  }

  Widget _header() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(
            Tok.pad, 14, Tok.pad, 26),
        decoration: const BoxDecoration(
          gradient: Tok.headerGradient,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(26),
            bottomRight: Radius.circular(26),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        alignment: Alignment.center,
                        child: const AppLogo(size: 26, markOnly: true),
                      ),
                      const SizedBox(width: 8),
                      Text('HalalScan',
                          style: tx(
                              size: 16.5,
                              weight: FontWeight.w800,
                              color: Colors.white)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.settings_outlined,
                          size: 20, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(_greeting(),
                  style: tx(
                      size: 12.5,
                      color: Colors.white.withValues(alpha: 0.82))),
              const SizedBox(height: 3),
              Text(
                t('home.headline'),
                style: tx(
                  size: 16.5,
                  weight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              // CTA besar
              GestureDetector(
                onTap: _openScanner,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.32),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.document_scanner_outlined,
                            size: 28, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(t('home.cta'),
                          style: tx(
                              size: 17,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.4)),
                      const SizedBox(height: 2),
                      Text(t('home.ctaSub'),
                          style: tx(
                              size: 11.5,
                              color:
                                  Colors.white.withValues(alpha: 0.8))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  // ---- stats 2 kolom ----
  Widget _statsRow() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Tok.pad),
        child: Row(
          children: [
            Expanded(
              child: _statCard(
                value: '$_total',
                label: t('home.statScanned'),
                icon: Icons.inventory_2_outlined,
                color: Tok.emSolid,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statCard(
                value: '$_needReview',
                label: t('home.statReview'),
                icon: Icons.error_outline,
                color: Tok.warnInk,
              ),
            ),
          ],
        ),
      );

  Widget _statCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Tok.card,
          borderRadius: BorderRadius.circular(Tok.radiusSm),
          border: Border.all(color: Tok.line),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: tx(
                          size: 20, weight: FontWeight.w800, color: Tok.ink)),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tx(size: 10.5, color: Tok.inkMute)),
                ],
              ),
            ),
          ],
        ),
      );

  // ---- kartu edukasi ----
  Widget _eduCard() => const Padding(
        padding: EdgeInsets.symmetric(horizontal: Tok.pad),
        child: EduCard(),
      );

  // ---- pindaian terakhir ----
  Widget _recentSection() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Tok.pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t('home.recent'),
                    style: tx(size: 13.5, weight: FontWeight.w800,
                        color: Tok.ink)),
                if (_total > 2)
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const HistoryScreenRoute()),
                    ),
                    child: Text(t('home.viewAll'),
                        style: tx(
                            size: 11,
                            weight: FontWeight.w700,
                            color: Tok.emSolid)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (_recent.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Tok.card,
                  borderRadius: BorderRadius.circular(Tok.radiusSm),
                  border: Border.all(color: Tok.line),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.document_scanner_outlined,
                        size: 34, color: Tok.inkMute),
                    const SizedBox(height: 8),
                    Text(t('home.emptyTitle'),
                        style: tx(size: 13, weight: FontWeight.w700,
                            color: Tok.ink)),
                    const SizedBox(height: 2),
                    Text(t('home.emptySub'),
                        style: tx(size: 11, color: Tok.inkMute)),
                  ],
                ),
              )
            else
              ..._recent.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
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
