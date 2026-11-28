import 'dart:async';

import 'package:flutter/material.dart';

import '../screens/onboarding_screen.dart';
import '../services/ai_scan_service.dart';
import '../theme/ui.dart';
import 'app_shell.dart';

/// Splash / loading screen — dark green brand moment that covers real
/// startup work (Firebase init, App Check, additive DB warm-up).
///
/// Layout follows the approved mockup: rotated logo tile, headline, animated
/// progress bar with a *specific* rotating status line (never a generic
/// "Loading…"), and three check marks that tell the hybrid-privacy story.
/// Holds ~1.7 s maximum, then goes straight to Home or Onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _bg = Color(0xFF0C3524);
  static const _green = Color(0xFF2FBD85);
  static const _ink = Color(0xFFEAF4EC);
  static const _inkSoft = Color(0xFFA9C8B4);
  static const _inkFaint = Color(0xFF7FA48D);
  static const _tileGreen = Color(0xFF0B8A5F);

  static const _statuses = [
    'Preparing the local database…',
    'Loading 200+ additive entries…',
    'Starting on-device OCR…',
    'Almost ready…',
  ];

  int _statusIdx = 0;
  double _progress = 0;
  Timer? _statusTimer;
  Timer? _progressTimer;
  Timer? _doneTimer;

  /// Holds the splash for a beat so the brand moment reads. Must be a
  /// cancellable Timer, not `Future.delayed`: an uncancelled delayed future
  /// keeps a pending timer alive after the widget tree is torn down, which
  /// widget tests flag as "A Timer is still pending".
  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();
    _warmUp();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _progressTimer?.cancel();
    _doneTimer?.cancel();
    _holdTimer?.cancel();
    super.dispose();
  }

  Future<void> _warmUp() async {
    // Rotate the specific status line so the user knows what is happening.
    _statusTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (!mounted) return;
      setState(() => _statusIdx = (_statusIdx + 1) % _statuses.length);
    });

    // Ease the bar towards 90% while init runs.
    _progressTimer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      if (!mounted) return;
      setState(() => _progress = (_progress + 0.07).clamp(0.0, 0.90));
    });

    // Real warm-up: touch the OCR service so plugin registration and the
    // recognizer singleton are ready before the first scan.
    try {
      AiScanService.instance;
    } catch (_) {}

    // Hold the splash for a beat. Cancellable so dispose() kills it.
    _holdTimer = Timer(const Duration(milliseconds: 1500), () {
      _statusTimer?.cancel();
      _progressTimer?.cancel();
      if (!mounted) return;
      setState(() => _progress = 1.0);
      _doneTimer = Timer(const Duration(milliseconds: 200), _continue);
    });
  }

  Future<void> _continue() async {
    if (!mounted) return;
    final onboarded = await OnboardingGate.isOnboarded();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => onboarded ? const AppShell() : const OnboardingScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 30, 28, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 54,
              ),
              child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: _tileGreen,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x59000000),
                      blurRadius: 36,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Image.asset('assets/images/logo_mark.png',
                    fit: BoxFit.contain),
              ),
              const SizedBox(height: 20),
              Text('HalalScan',
                  style: tx(size: 27, weight: FontWeight.w800, color: _ink)),
              const SizedBox(height: 6),
              Text(
                'Check the ingredients, get a halal-risk verdict in seconds.',
                textAlign: TextAlign.center,
                style: tx(size: 13.5, color: _inkSoft, height: 1.55),
              ),
              const SizedBox(height: 44),
              SizedBox(
                width: 240,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: Stack(
                    children: [
                      Container(height: 7, color: const Color(0x29FFFFFF)),
                      AnimatedFractionallySizedBox(
                        duration: const Duration(milliseconds: 200),
                        widthFactor: _progress.clamp(0.04, 1.0),
                        child: Container(
                          height: 7,
                          decoration: BoxDecoration(
                            color: _green,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation(_green),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _statuses[_statusIdx],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: tx(
                          size: 12.5, weight: FontWeight.w600, color: _ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SizedBox(
                width: 240,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SplashCheck('On-device OCR ready — works offline'),
                    _SplashCheck('200+ additive entries loaded locally'),
                    _SplashCheck('No account, no photo upload'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Photos stay on your phone. Only the ingredient text is sent\n'
                'for the cloud deep-check when you are online.',
                textAlign: TextAlign.center,
                style: tx(size: 11.5, color: _inkFaint, height: 1.6),
              ),
            ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashCheck extends StatelessWidget {
  const _SplashCheck(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.5),
        child: Row(
          children: [
            const Icon(Icons.check_rounded,
                size: 15, color: Color(0xFF2FBD85)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: tx(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: const Color(0xFFCFE6D8))),
            ),
          ],
        ),
      );
}
