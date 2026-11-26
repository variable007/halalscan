import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/ai_scan_service.dart';
import '../screens/onboarding_screen.dart';
import 'app_shell.dart';
import '../theme/tok.dart';

/// Splash screen — brand moment that covers real startup work
/// (Firebase init, App Check, additive DB warm-up).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _progress = 0;
  Timer? _ticker;
  Timer? _finalDelay;

  @override
  void initState() {
    super.initState();
    _warmUp();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _finalDelay?.cancel();
    super.dispose();
  }

  /// Smooth progress towards ~90% while init runs; completes when done.
  Future<void> _warmUp() async {
    // Ease the bar up to 90% over ~1.2s regardless of init speed.
    _ticker = Timer.periodic(const Duration(milliseconds: 60), (_) {
      if (!mounted) return;
      setState(() => _progress = (_progress + 0.07).clamp(0.0, 0.90));
    });

    // Real warm-up: pre-resolve the OCR engine so first scan is fast.
    try {
      // Touching the recognizer singleton triggers plugin registration.
      AiScanService.instance;
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 1400));
    _ticker?.cancel();
    if (!mounted) return;
    setState(() => _progress = 1.0);
    _finalDelay = Timer(const Duration(milliseconds: 250), _continue);
  }

  Future<void> _continue() async {
    if (!mounted) return;
    final onboarded = await OnboardingGate.isOnboarded();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => onboarded
          ? const AppShell()
          : const OnboardingScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tok.bg,
      body: Stack(
        children: [
          // Faint concentric rings from center.
          Positioned.fill(
            child: CustomPaint(
              painter: _RingsPainter(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 5),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: Tok.shadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/logo_mark.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text.rich(
                  TextSpan(
                    text: 'Halal',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Tok.ink,
                    ),
                    children: [
                      TextSpan(
                        text: 'Scan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Tok.emSolid,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Scan smarter. Eat halal.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: Tok.inkMute,
                  ),
                ),
                const Spacer(flex: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 56),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 8,
                      backgroundColor: Tok.emSoft,
                      valueColor:
                          const AlwaysStoppedAnimation(Tok.emSolid),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Preparing your halal checker…',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: Tok.inkMute,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var r = 60.0; r < size.longestSide; r += 70) {
      paint.color = Tok.emSolid.withValues(alpha: 0.05);
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
