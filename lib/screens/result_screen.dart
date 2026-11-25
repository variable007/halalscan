import 'package:flutter/material.dart';

import '../models/scan_result.dart';

/// Layar Hasil (FR-06): vonis besar berwarna + ikon, lencana jalur,
/// daftar bahan kritis, penjelasan bisa dibuka-tutup, disclaimer tetap.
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
    final statusColor = r.statusColor();
    final statusBg = r.statusBg();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F3),
      body: SafeArea(
        child: Column(
          children: [
            // header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Hasil Pindai',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: r.isOnDevicePath ? const Color(0xFFFFFFFF) : const Color(0xFF0C6B44),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: r.isOnDevicePath ? const Color(0xFFE5E2D8) : const Color(0xFF0C6B44),
                      ),
                    ),
                    child: Text(
                      r.isOnDevicePath
                          ? '⚡ On-device · Offline'
                          : '☁️ Cloud Deep-check',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: r.isOnDevicePath ? const Color(0xFF5C6B62) : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                children: [
                  // ---- verdict ----
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 13),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: statusColor.withValues(alpha: 0.35), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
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
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Tidak ditemukan bahan berisiko'
                          '${r.issues.isEmpty ? '' : ' · ${r.issues.length} bahan perlu dicek'}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF4C5A50), height: 1.45),
                        ),
                        const SizedBox(height: 9),
                        // confidence bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Container(
                            height: 6,
                            color: Colors.white,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: r.confidence.clamp(0.0, 1.0),
                              child: Container(color: statusColor),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Keyakinan ${(r.confidence * 100).round()}%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ---- bahan kritis ----
                  if (r.issues.isNotEmpty) ...[
                    const _SectionLabel('Bahan kritis'),
                    const SizedBox(height: 7),
                    ...r.issues.map(
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: i.issueStatus == ScanStatus.berisiko
                                  ? const Color(0xFFF5C2C2)
                                  : const Color(0xFFF0D9A8),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                i.name,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF14231B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                i.reason,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF5C6B62),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  // ---- deep-check cloud ----
                  if (r.cloudExplanation != null) ...[
                    const _SectionLabel('Hasil deep-check · Cloud'),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF7BC9A3), width: 1.5),
                      ),
                      child: Text(
                        r.cloudExplanation!,
                        style: const TextStyle(
                          fontSize: 11.8,
                          color: Color(0xFF33413A),
                          height: 1.55,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ---- penjelasan collapsible ----
                  if (r.cloudExplanation == null)
                    GestureDetector(
                      onTap: () => setState(() => _explanationOpen = !_explanationOpen),
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: const Color(0xFFE5E2D8)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Kenapa vonis ini keluar?',
                                  style: TextStyle(fontSize: 11.5, color: Color(0xFF5C6B62)),
                                ),
                                Icon(
                                  _explanationOpen ? Icons.expand_less : Icons.expand_more,
                                  size: 18,
                                  color: const Color(0xFF5C6B62),
                                ),
                              ],
                            ),
                            if (_explanationOpen) ...[
                              const SizedBox(height: 7),
                              const Text(
                                'Vonis dihitung dari pencocokan tiap bahan dengan database '
                                'aditif lokal (200+ entri). Bahan di luar daftar dinilai '
                                'berdasarkan kategori umumnya. Hasil ini berjalan '
                                'sepenuhnya di perangkat — tidak ada data yang dikirim keluar.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF5C6B62),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: widget.onScanAgain ?? () => Navigator.of(context).maybePop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0C6B44),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text(
                        'PINDAI LAGI',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.only(top: 8),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: Color(0xFFD8D4C6))),
                    ),
                    child: const Text(
                      'HalalScan adalah alat skrining awal, bukan penentu status halal. '
                      'Periksa logo sertifikasi resmi BPJPH pada kemasan.',
                      style: TextStyle(fontSize: 9.5, color: Color(0xFF5C6B62), height: 1.45),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: Color(0xFF5C6B62),
      ),
    );
  }
}