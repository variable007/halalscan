import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/ai_scan_service.dart';
import 'result_screen.dart';

/// Layar Proses (FR-04): ring animation + langkah berurutan.
/// Jalankan OCR on-device sekali, tampilkan progres, lalu otomatis
/// pindah ke [ResultScreen] dengan hasilnya.
class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  int _step = 0; // 0..3
  static const _stepCount = 4;
  static const _labels = [
    'Membaca teks (OCR)',
    'Mengenali bahan',
    'Mencocokkan database',
    'Menyusun vonis',
  ];

  @override
  void initState() {
    super.initState();
    _runPipeline();
  }

  Future<void> _runPipeline() async {
    // Langkah 0: mulai OCR. Timer biar UI langkahnya kebaca manusia.
    final timer = Stream.periodic(
      const Duration(milliseconds: 700),
      (i) => i,
    ).take(_stepCount - 1).listen((i) {
      if (mounted) setState(() => _step = i + 1);
    });

    ScanResult result;
    try {
      result = await AiScanService.instance.scanImagePath(widget.imagePath);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Gagal memproses gambar: $e'),
      ));
      Navigator.of(context).pop();
      return;
    }

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _step = _stepCount - 1);
    timer.cancel();

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Menganalisis',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF14231B),
          ),
        ),
        leading: const BackButton(color: Color(0xFF14231B)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // progress ring
            SizedBox(
              width: 128,
              height: 128,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox(
                    width: 128,
                    height: 128,
                    child: CircularProgressIndicator(
                      strokeWidth: 7,
                      value: null,
                      color: Color(0xFF0C6B44),
                      backgroundColor: Color(0xFFE5E2D8),
                    ),
                  ),
                  Text(
                    '${((_step + 1) / _stepCount * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0C6B44),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            // steps
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: List.generate(_stepCount, (i) {
                  final done = i < _step;
                  final active = i == _step;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        _StepDot(done: done, active: active, index: i),
                        const SizedBox(width: 12),
                        Text(
                          _labels[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: done || active
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: done || active
                                ? const Color(0xFF14231B)
                                : const Color(0xFF5C6B62),
                          ),
                        ),
                        if (i == 0 && done) ...[
                          const Spacer(),
                          const Text(
                            '0,8 dtk',
                            style: TextStyle(
                                fontSize: 10.5, color: Color(0xFF5C6B62)),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Analisis berjalan di perangkat. Tidak ada foto yang dikirim.',
                style: TextStyle(fontSize: 11, color: Color(0xFF5C6B62)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.done,
    required this.active,
    required this.index,
  });

  final bool done;
  final bool active;
  final int index;

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white;
    Color border = const Color(0xFF5C6B62);
    Widget child = const SizedBox();

    if (done) {
      bg = const Color(0xFF0C6B44);
      border = const Color(0xFF0C6B44);
      child = const Icon(Icons.check, size: 13, color: Colors.white);
    } else if (active) {
      bg = const Color(0xFFE7F4EC);
      border = const Color(0xFF0C6B44);
      child = Text(
        '${index + 1}',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Color(0xFF0C6B44),
        ),
      );
    } else {
      child = Text(
        '${index + 1}',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Color(0xFF5C6B62),
        ),
      );
    }

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 1.4),
      ),
      child: Center(child: child),
    );
  }
}