import 'package:flutter/material.dart';

import '../screens/camera_screen.dart';
import '../screens/home_screen.dart';
import '../screens/history_screen.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// App shell: 3-tab nav bawah — Beranda | [PINDAI] | Riwayat.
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
        children: const [
          HomeScreen(),
          CameraScreen(),
          HistoryScreen(),
        ],
      ),
      bottomNavigationBar: _tabBar(),
    );
  }

  Widget _tabBar() => Container(
        decoration: BoxDecoration(
          color: Tok.card,
          boxShadow: [
            BoxShadow(
              color: const Color(0x140A2E22),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: 1.0,
            maxScaleFactor: 1.1,
            child: SizedBox(
              height: 62,
              child: Row(
                children: [
                  _tab(0, Icons.home_rounded, 'Beranda'),
                  _scanTab(),
                  _tab(2, Icons.history_rounded, 'Riwayat'),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _scanTab() => Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _idx = 1),
          behavior: HitTestBehavior.opaque,
          child: Semantics(
            button: true,
            label: 'Pindai komposisi',
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Tok.emSolid, Tok.em],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Tok.em.withValues(alpha: 0.32),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.document_scanner_outlined,
                      size: 24, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text('Pindai',
                    style: tx(
                        size: 10,
                        weight: FontWeight.w700,
                        color: Tok.emSolid)),
              ],
            ),
          ),
        ),
      );

  Widget _tab(int i, IconData icon, String label) {
    final active = _idx == i;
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
                  color: active ? Tok.emSolid : Tok.inkMute),
              const SizedBox(height: 3),
              Text(label,
                  style: tx(
                      size: 10,
                      weight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? Tok.emSolid : Tok.inkMute)),
            ],
          ),
        ),
      ),
    );
  }
}
