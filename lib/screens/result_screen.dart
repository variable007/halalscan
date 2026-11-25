import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';

/// Layar Hasil (mockup screen 4 & 5):
/// verdict besar berwarna + ikon + confidence, lencana jalur,
/// bahan kritis, deep-check cloud (gradient border), disclaimer tetap.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.result, this.onScanAgain});

  final ScanResult result;
  final VoidCallback? onScanAgain;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _explanationOpen = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;

    // Warna verdict (mockup .verdict.ok / .verdict.warn)
    final (verdictBg, verdictBorder, verdictFg, verdictIconBg) =
        switch (r.status) {
      ScanStatus.aman => (
          Tok.grnBg,
          Tok.grnBorder,
          Tok.grnT,
          Tok.grnIcon,
        ),
      ScanStatus.cekLanjut => (
          Tok.amberBg,
          Tok.amberBorder,
          Tok.amberT,
          const Color(0xFFD97706),
        ),
      ScanStatus.berisiko => (
          Tok.redBg,
          Tok.redBorder,
          Tok.redT,
          Tok.redT,
        ),
    };

    final verdictDesc = switch (r.status) {
      ScanStatus.aman =>
        'Tidak ditemukan bahan berisiko dari ${(r.rawText ?? '').split(',').length} bahan terbaca',
      ScanStatus.cekLanjut =>
        '${r.issues.length} bahan perlu dipastikan sumbernya',
      ScanStatus.berisiko =>
        '${r.issues.length} bahan tidak halal ditemukan',
    };

    return Scaffold(
      backgroundColor: Tok.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ---- header ----
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).maybePop(),
                        child: const Icon(Icons.arrow_back, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Text('Hasil Pindai',
                          style: tx(
                              size: 14.5,
                              weight: FontWeight.w700,
                              color: Tok.ink)),
                    ],
                  ),
                  // lencana jalur
                  r.isOnDevicePath && !r.cloudDone
                      ? chip(
                          text: '⚡ On-device · Offline',
                          bg: Colors.white,
                          fg: Tok.mut,
                          border: Tok.line,
                        )
                      : chip(
                          text: '☁️ Cloud Deep-check',
                          bg: Tok.em,
                          fg: Colors.white,
                          border: Tok.em,
                        ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  // ---- verdict ----
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 13),
                    decoration: BoxDecoration(
                      color: verdictBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: verdictBorder, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: verdictIconBg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            r.status == ScanStatus.aman
                                ? Icons.check
                                : r.status == ScanStatus.cekLanjut
                                    ? Icons.question_mark
                                    : Icons.priority_high,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          r.statusLabel(),
                          style: tx(
                            size: 20,
                            weight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: verdictFg,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          verdictDesc,
                          textAlign: TextAlign.center,
                          style: tx(size: 11, color: Tok.mut, height: 1.45),
                        ),
                        const SizedBox(height: 9),
                        // confidence bar (mockup .conf)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Container(
                            height: 6,
                            color: Colors.white,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: r.confidence.clamp(0.0, 1.0),
                              child: Container(color: verdictIconBg),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Keyakinan ${(r.confidence * 100).round()}%',
                          style: tx(
                            size: 10,
                            weight: FontWeight.w700,
                            color: verdictFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ---- bahan kritis / diperiksa ----
                  if (r.issues.isNotEmpty) ...[
                    sectionLbl('Bahan kritis'),
                    const SizedBox(height: 7),
                    ...r.issues.map(
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 9),
                          decoration: BoxDecoration(
                            color: i.issueStatus == ScanStatus.berisiko
                                ? const Color(0xFFFFFDF4)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: i.issueStatus == ScanStatus.berisiko
                                  ? Tok.redBorder
                                  : Tok.amberBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                i.name,
                                style: tx(
                                    size: 12.5,
                                    weight: FontWeight.w700,
                                    color: Tok.ink),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                i.reason,
                                style: tx(
                                    size: 11,
                                    color: Tok.mut,
                                    height: 1.45),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    sectionLbl('Bahan yang diperiksa'),
                    const SizedBox(height: 7),
                    card(
                      radius: 13,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _amanSummary(r),
                            style: tx(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: Tok.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bahan umum — tidak termasuk daftar rawan.',
                            style: tx(size: 11, color: Tok.mut, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // ---- deep-check cloud (gradient border) ----
                  if (r.cloudExplanation != null) ...[
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Tok.em,
                          width: 2,
                        ),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.white, Color(0xFFF4FBF7)],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Hasil deep-check · Gemini Cloud',
                                  style: tx(
                                      size: 9.5,
                                      weight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: Tok.em)),
                              pill('SELESAI', ScanStatus.aman),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            r.cloudExplanation!,
                            style: tx(
                                size: 11.8,
                                color: const Color(0xFF33413A),
                                height: 1.55),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ---- penjelasan collapsible ----
                  if (r.cloudExplanation == null)
                    GestureDetector(
                      onTap: () =>
                          setState(() => _explanationOpen = !_explanationOpen),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: Tok.line),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text('▸ Kenapa vonis ini keluar?',
                                    style:
                                        tx(size: 11.5, color: Tok.mut)),
                                Icon(
                                  _explanationOpen
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  size: 18,
                                  color: Tok.mut,
                                ),
                              ],
                            ),
                            if (_explanationOpen) ...[
                              const SizedBox(height: 7),
                              Text(
                                'Vonis dihitung dari pencocokan tiap bahan dengan '
                                'database aditif lokal (200+ entri). Bahan di luar '
                                'daftar dinilai berdasarkan kategori umumnya. '
                                'Hasil ini berjalan sepenuhnya di perangkat — '
                                'tidak ada data yang dikirim keluar.',
                                style: tx(
                                    size: 11, color: Tok.mut, height: 1.5),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // ---- PINDAI LAGI ----
                  primaryBtn('PINDAI LAGI',
                      widget.onScanAgain ??
                          () => Navigator.of(context).maybePop()),

                  const SizedBox(height: 12),
                  disclaimer(
                    'Skrining awal, bukan penentu status halal. Periksa logo '
                    'sertifikasi resmi BPJPH pada kemasan.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _amanSummary(ScanResult r) {
    final raw = r.rawText ?? '';
    final parts = raw
        .split(RegExp(r'[,;\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(3)
        .toList();
    if (parts.isEmpty) return 'Bahan umum';
    return parts.join(', ');
  }
}
