import 'package:flutter/material.dart';

import '../screens/camera_screen.dart';
import '../screens/home_screen.dart';
import '../screens/history_screen.dart';
import '../screens/settings_screen.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// App shell dengan tab bar bawah sesuai referensi:
/// Beranda | [PINDAI] | Riwayat | Pengaturan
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
          SettingsScreen(),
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
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _tab(0, Icons.home_rounded, 'Beranda'),
                _tab(1, Icons.qr_code_scanner_rounded, 'Pindai'),
                _tab(2, Icons.history_rounded, 'Riwayat'),
                _tab(3, Icons.settings_outlined, 'Pengaturan'),
              ],
            ),
          ),
        ),
      );

  Widget _tab(int i, IconData icon, String label) {
    final active = _idx == i;
    final isScan = i == 1;

    if (isScan) {
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _idx = i),
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Tok.emLight, Tok.emBright],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Tok.em.withValues(alpha: 0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.document_scanner_outlined,
                    size: 22, color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(label,
                  style: tx(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: Tok.emSolid)),
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _idx = i),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 22,
                color: active ? Tok.emSolid : Tok.inkMute),
            const SizedBox(height: 3),
            Text(label,
                style: tx(
                    size: 9.5,
                    weight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? Tok.emSolid : Tok.inkMute)),
          ],
        ),
      ),
    );
  }
}
