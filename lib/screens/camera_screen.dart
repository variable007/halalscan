import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/history_store.dart';
import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import 'manual_input_screen.dart';
import 'processing_screen.dart';
import 'result_screen.dart';

/// Layar Kamera (mockup screen 2) — panduan framing, shutter, galeri, ketik manual.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _flashOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171A17),
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            Expanded(child: _viewfinder()),
            _shutterRow(),
          ],
        ),
      ),
    );
  }

  // ---- header ----
  Widget _header() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 8),
                Text(t('camera.title'),
                    style: tx(
                        size: 14.5,
                        weight: FontWeight.w700,
                        color: Colors.white)),
              ],
            ),
            chip(
              text: t('camera.onDevice'),
              bg: const Color(0xFF232823),
              fg: const Color(0xFFC9CFC6),
              border: const Color(0xFF333A33),
            ),
          ],
        ),
      );

  // ---- viewfinder ----
  Widget _viewfinder() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF20241F),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            Center(child: _labelPhoto()),
            Center(
              child: CustomPaint(
                size: const Size(196, 236),
                painter: _DashedBorderPainter(
                  color: Colors.white.withValues(alpha: 0.85),
                  radius: 14,
                  dashWidth: 6,
                  dashGap: 4,
                  strokeWidth: 2,
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () => setState(() => _flashOn = !_flashOn),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _flashOn ? Icons.flash_on : Icons.flash_off,
                        size: 15,
                        color: _flashOn ? Tok.em : const Color(0xFF9AA79C),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _flashOn ? t('camera.flashOn') : t('camera.flashOff'),
                        style: tx(
                            size: 11.5,
                            weight: FontWeight.w600,
                            color: const Color(0xFFF2F5F2)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    t('camera.frameHint'),
                    style: tx(
                        size: 11,
                        weight: FontWeight.w600,
                        color: const Color(0xFFE8EAE4)),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  // ---- label komposisi palsu (mockup .label-photo) ----
  Widget _labelPhoto() => Transform.rotate(
        angle: -0.035,
        child: Container(
          width: 172,
          padding:
              const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F1E6),
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('KOMPOSISI / INGREDIENTS',
                  style: tx(
                      size: 9,
                      weight: FontWeight.w800,
                      letterSpacing: 1,
                      color: const Color(0xFF333333))),
              const SizedBox(height: 4),
              Text(
                'Gula, tepung terigu, minyak nabati (mengandung '
                'antioksidan TBHQ), kakao bubuk, susu bubuk, '
                'pengemulsi lesitin kedelai (E322), garam, '
                'perisa sintetik vanila...',
                style: tx(
                    size: 6.8,
                    color: const Color(0xFF555555),
                    height: 1.55),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 20,
                width: double.infinity,
                child: CustomPaint(painter: _BarcodePainter()),
              ),
            ],
          ),
        ),
      );

  // ---- shutter row ----
  Widget _shutterRow() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 22),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _MiniButton(
              icon: Icons.photo_library_outlined,
              label: t('camera.gallery'),
              onTap: () => _capture(context, ImageSource.gallery),
            ),
            GestureDetector(
              onTap: () => _capture(context, ImageSource.camera),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  color: Tok.em,
                ),
              ),
            ),
            _MiniButton(
              icon: Icons.keyboard_outlined,
              label: t('camera.manual'),
              onTap: () => _manualInput(context),
            ),
          ],
        ),
      );

  // ---- aksi ----
  Future<void> _manualInput(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ManualInputScreen()),
    );
    if (context.mounted) setState(() {});
  }

  Future<void> _capture(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final XFile? file;
    try {
      file = await picker.pickImage(
        source: source,
        maxWidth: 2000,
        imageQuality: 90,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(t.f('camera.error', {'e': '$e'})),
      ));
      return;
    }
    if (file == null) return;
    if (!context.mounted) return;
    await _runPipeline(context, file.path);
  }

  Future<void> _runPipeline(BuildContext context, String imagePath) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProcessingScreen(imagePath: imagePath),
      ),
    );
    if (result == null || !context.mounted) return;
    await HistoryStore.instance.add(result);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Tok.line),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 19, color: Tok.ink),
          ),
          const SizedBox(height: 3),
          Text(label, style: tx(size: 9.5, color: Tok.mut)),
        ],
      ),
    );
  }
}

/// Border putus-putus (mockup .focus pakai dashed border, Flutter tak punya).
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.dashWidth,
    required this.dashGap,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double dashWidth;
  final double dashGap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final next = dist + dashWidth;
        canvas.drawPath(
          metric.extractPath(dist, next.clamp(0.0, metric.length)),
          paint,
        );
        dist = next + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// Barcode pseudo-random (mockup pakai repeating-linear-gradient).
class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF222222);
    const widths = [2.0, 1.0, 3.0, 1.0, 2.0, 2.0, 1.0, 3.0];
    double x = 0;
    int i = 0;
    while (x < size.width) {
      final w = widths[i % widths.length];
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w + 1.5;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
