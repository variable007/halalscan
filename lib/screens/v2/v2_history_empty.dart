import 'package:flutter/material.dart';

import '../../theme/ui.dart';
import 'v2_tokens.dart';

/// Empty history state (mockup `.empty-hero`): animated scan frame, one
/// headline, one line of explanation, primary CTA, and a 3-step "how it
/// works" card. Summary card, filter chips and live search are deliberately
/// NOT rendered here — showing "0 Safe · 0 Check · 0 Risky" reads as broken.
class V2HistoryEmpty extends StatelessWidget {
  const V2HistoryEmpty({super.key, required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        children: [
          const SizedBox(height: 18),
          const _ScanIllustration(),
          const SizedBox(height: 16),
          Text(
            'No products scanned yet',
            textAlign: TextAlign.center,
            style: tx(
                size: 20,
                weight: FontWeight.w800,
                color: V2.ink,
                height: 1.3),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan your first ingredients label — the result is saved here '
            'with its verdict and the reasons behind it.',
            textAlign: TextAlign.center,
            style: tx(size: 13.5, color: V2.inkSoft, height: 1.6),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: onScan,
              icon: const Icon(Icons.document_scanner_outlined, size: 19),
              label: const Text('Scan your first product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: V2.greenSolid,
                foregroundColor: Colors.white,
                elevation: 0,
                textStyle: tx(size: 15, weight: FontWeight.w800),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
            decoration: BoxDecoration(
              color: V2.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: V2.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HOW IT WORKS',
                    style: tx(
                        size: 11.5,
                        weight: FontWeight.w800,
                        color: V2.inkFaint,
                        letterSpacing: 1.1)),
                const SizedBox(height: 11),
                _howRow('1', 'Photograph the ingredients',
                    'Point the camera at the composition list on the pack.'),
                _howRow('2', 'Get a verdict in seconds',
                    'Safe, Check or Risky — plus which ingredients caused it.'),
                _howRow('3', 'Stored on this device only',
                    'No account, no photo upload. Search it again any time.'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lock_outline_rounded,
                  size: 15, color: V2.greenSolid),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Label photos never leave your phone. Scan history is '
                  'stored locally on this device.',
                  style: tx(size: 12, color: V2.inkSoft, height: 1.55),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _howRow(String n, String title, String desc) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFE7F4EC),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(n,
                  style: tx(
                      size: 12,
                      weight: FontWeight.w800,
                      color: V2.greenSolid)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: tx(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: V2.ink,
                          height: 1.35)),
                  const SizedBox(height: 1),
                  Text(desc,
                      style: tx(
                          size: 12.5, color: V2.inkSoft, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      );
}

/// Animated scan frame: four corner brackets + a travelling beam.
class _ScanIllustration extends StatefulWidget {
  const _ScanIllustration();

  @override
  State<_ScanIllustration> createState() => _ScanIllustrationState();
}

class _ScanIllustrationState extends State<_ScanIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 148,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _CornerPainter(V2.greenSolid)),
          ),
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_c.value);
              return Positioned(
                top: 20 + t * 104,
                left: 18,
                right: 18,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: V2.greenSolid.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              );
            },
          ),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F4EC),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.local_offer_outlined,
                size: 34, color: V2.greenSolid),
          ),
        ],
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const l = 30.0;
    const r = 14.0;
    // top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, l)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(l, 0),
      p,
    );
    // top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - l, 0)
        ..lineTo(size.width - r, 0)
        ..quadraticBezierTo(size.width, 0, size.width, r)
        ..lineTo(size.width, l),
      p,
    );
    // bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - l)
        ..lineTo(0, size.height - r)
        ..quadraticBezierTo(0, size.height, r, size.height)
        ..lineTo(l, size.height),
      p,
    );
    // bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - l, size.height)
        ..lineTo(size.width - r, size.height)
        ..quadraticBezierTo(
            size.width, size.height, size.width, size.height - r)
        ..lineTo(size.width, size.height - l),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
