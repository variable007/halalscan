import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/tok.dart';
import '../theme/ui.dart';
import '../widgets/app_shell.dart';

/// Gate widget: shows onboarding on first launch, Home afterwards.
class OnboardingGate extends StatelessWidget {
  const OnboardingGate({super.key});

  static Future<bool> isOnboarded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_done') ?? false;
  }

  @override
  Widget build(BuildContext context) => const OnboardingScreen();
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _slides = [
    _Slide(
      emoji: '📸',
      accent: Tok.emSolid,
      title: 'Scan smarter.\nEat halal.',
      sub:
          'Point your camera at any ingredient label. HalalScan reads it '
          'on-device and gives you a risk verdict in seconds — even offline.',
    ),
    _Slide(
      emoji: '🔬',
      accent: Tok.warnInk,
      title: 'Know what\u2019s inside.',
      sub:
          'Ambiguous additives like E471 or gelatin are flagged and '
          'explained in plain language, so you always know what to check.',
    ),
    _Slide(
      emoji: '🗂️',
      accent: Tok.safe,
      title: 'Track your history.',
      sub:
          'Every scan is saved on your device with its verdict. Pick your '
          'country once and HalalScan tailors the screening for you.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AppShell()));
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      backgroundColor: Tok.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 16),
                child: TextButton(
                  onPressed: _finish,
                  child: Text('Skip',
                      style: tx(size: 13, color: Tok.inkMute)),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final s in _slides) _slide(s),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: i == _page ? Tok.emSolid : Tok.line,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      if (isLast) {
                        _finish();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Tok.emLight, Tok.emBright],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: Tok.em.withValues(alpha: 0.32),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slide(_Slide s) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: Tok.line),
                boxShadow: Tok.shadowSoft,
              ),
              alignment: Alignment.center,
              child: Text(s.emoji, style: const TextStyle(fontSize: 64)),
            ),
            const SizedBox(height: 40),
            Text(
              s.title,
              textAlign: TextAlign.center,
              style: tx(size: 24, weight: FontWeight.w800, color: Tok.ink, height: 1.25),
            ),
            const SizedBox(height: 14),
            Text(
              s.sub,
              textAlign: TextAlign.center,
              style: tx(size: 13, color: Tok.inkMute, height: 1.5),
            ),
          ],
        ),
      );
}

class _Slide {
  const _Slide({
    required this.emoji,
    required this.accent,
    required this.title,
    required this.sub,
  });
  final String emoji;
  final Color accent;
  final String title;
  final String sub;
}
