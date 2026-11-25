import 'package:flutter/material.dart';

import '../theme/tok.dart';
import '../theme/ui.dart';

/// Layar Pengaturan (tab ke-4 ⚙ di mockup). Fokus: status jalur AI, clear data,
/// disclaimer, tentang app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tok.bg,
      appBar: AppBar(
        backgroundColor: Tok.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Tok.ink),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'Pengaturan',
          style: tx(size: 16, weight: FontWeight.w800, color: Tok.ink),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const SizedBox(height: 4),

            // ---- status jalur AI ----
          sectionLbl('Jalur AI'),
          const SizedBox(height: 8),
          card(
            child: Column(
              children: [
                _pathRow(
                  '🟢 On-device',
                  'SIAP · OFFLINE',
                  'OCR + database aditif lokal (200+ entri).',
                ),
                const SizedBox(height: 10),
                _pathRow(
                  '☁️ Deep-check',
                  'MENUNGGU INTERNET',
                  'Gemini Cloud — aktif saat Firebase AI Logic terhubung.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---- privasi ----
          sectionLbl('Privasi'),
          const SizedBox(height: 8),
          card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Riwayat scan disimpan lokal di perangkat (SharedPreferences). '
                  'Tidak ada foto yang dikirim ke server. Saat deep-check cloud '
                  'aktif, hanya teks daftar bahan yang dikirim.',
                  style: tx(size: 11.5, color: Tok.mut, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---- tentang ----
          sectionLbl('Tentang'),
          const SizedBox(height: 8),
          card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HalalScan v1.0.0',
                    style: tx(size: 12.5, weight: FontWeight.w700, color: Tok.ink)),
                const SizedBox(height: 4),
                Text(
                  'Skrining awal berbasis AI on-device. Bukan penentu status halal. '
                  'Selalu periksa logo sertifikasi resmi BPJPH pada kemasan.',
                  style: tx(size: 11, color: Tok.mut, height: 1.45),
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _pathRow(String label, String badge, String sub) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: tx(size: 12.5, weight: FontWeight.w700, color: Tok.ink)),
                const SizedBox(height: 2),
                Text(sub, style: tx(size: 10.5, color: Tok.mut, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          chip(
            text: badge,
            bg: Tok.pathBg,
            fg: Tok.mut,
            fontSize: 9,
          ),
        ],
      );
}
