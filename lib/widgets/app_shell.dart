import 'package:flutter/material.dart';

import '../screens/camera_screen.dart';
import '../screens/history_screen.dart';
import '../screens/v2/home_screen_v2.dart';
import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import '../screens/v2/v2_tokens.dart' as navv2;

/// Pengaturan dipindah ke ikon gear di header Beranda (low-frequency).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tok.bg,
      body: IndexedStack(
        index: _idx,
        children: [
          HomeScreenV2(onSeeAll: () => setState(() => _idx = 2)),
          const CameraScreen(),
          HistoryScreen(onScan: () => setState(() => _idx = 1)),
        ],
      ),
      bottomNavigationBar: _tabBar(),
    );
  }

  Widget _tabBar() => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0x14103C26),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: 1.0,
            maxScaleFactor: 1.1,
            child: SizedBox(
              height: 70,
              child: Row(
                children: [
                  _tab(0, Icons.home_rounded, t('nav.home')),
                  _scanTab(),
                  _tab(2, Icons.history_rounded, t('nav.history')),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _scanTab() {
    // On the Scan screen the nav goes flat: the camera already owns the only
    // raised green control (the shutter), so no duplicated FAB.
    final onScan = _idx == 1;
    if (onScan) {
      return _tab(1, Icons.document_scanner_outlined, t('nav.scan'),
          activeColor: navv2.V2.greenBright);
    }
    return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _idx = 1),
          behavior: HitTestBehavior.opaque,
          child: Semantics(
            button: true,
            label: t('nav.scanSemantic'),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: -26,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: navv2.V2.navScanGradient,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x610E7A4F),
                          blurRadius: 22,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(Icons.document_scanner_outlined,
                        size: 26, color: Colors.white),
                  ),
                ),
                Positioned(
                  bottom: 6,
                  left: 0,
                  right: 0,
                  child: Text(t('nav.scan'),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tx(
                          size: 12,
                          weight: FontWeight.w700,
                          color: navv2.V2.greenSolid)),
                ),
              ],
            ),
          ),
        ),
      );
  }

  Widget _tab(int i, IconData icon, String label, {Color? activeColor}) {
    final active = _idx == i;
    final on = activeColor ?? navv2.V2.greenSolid;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _idx = i),
        behavior: HitTestBehavior.opaque,
        child: Semantics(
          button: true,
          label: label,
          selected: active,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 24,
                  color: active ? on : navv2.V2.navIdle),
              const SizedBox(height: 3),
              Text(label,
                  style: tx(
                      size: 12,
                      weight: active ? FontWeight.w700 : FontWeight.w600,
                      color: active ? on : navv2.V2.navIdle)),
            ],
          ),
        ),
      ),
    );
  }
}
