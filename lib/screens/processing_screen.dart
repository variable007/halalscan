import 'dart:async' show Timer;
import 'dart:io' show InternetAddress;

import 'package:flutter/material.dart';

import '../models/scan_result.dart';
import '../services/ai_scan_service.dart';
import '../services/l10n.dart';
import '../theme/tok.dart';
import '../theme/ui.dart';
import 'result_screen.dart';

/// Layar Proses Hybrid (mockup screen 3) — layar jualan tema.
/// Step list dengan dot check / spinner + tombol "LIHAT HASIL AWAL →".
/// User tidak pernah terkunci di layar ini.
class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  int _step = 0; // 0..2
  static const _stepCount = 3;

  static const _titleKeys = [
    'proc.step1',
    'proc.step2',
    'proc.step3',
  ];
  static const _subKeys = [
    'proc.step1Sub',
    'proc.step2Sub',
    'proc.step3Sub',
  ];

  ScanResult? _result;
  bool _cloudDone = false;
  bool _autoAdvanced = false;
  Timer? _advanceTimer;
  CloudPhase _cloudPhase = CloudPhase.idle;

  /// null = still checking, true = online, false = offline.
  bool? _online;

  @override
  void initState() {
    super.initState();
    _checkNetwork();
    _runPipeline();
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    super.dispose();
  }

  /// Real connectivity probe — the header chip must never claim
  /// "Airplane mode" while the device is actually online.
  Future<void> _checkNetwork() async {
    try {
      final res = await InternetAddress.lookup('firebase.google.com')
          .timeout(const Duration(seconds: 3));
      final online = res.isNotEmpty && res.first.rawAddress.isNotEmpty;
      if (mounted) setState(() => _online = online);
    } catch (_) {
      if (mounted) setState(() => _online = false);
    }
  }

  Future<void> _runPipeline() async {
    final timer = Stream.periodic(
      const Duration(milliseconds: 900),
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
        content: Text(t.f('proc.error', {'e': '$e'})),
      ));
      Navigator.of(context).pop();
      return;
    }

    timer.cancel();
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // Nano triage reasoning (FR-04): on-device inference over OCR text +
    // local DB findings via Firebase AI Logic hybrid (PREFER_ON_DEVICE).
    // Fire-and-forget — the DB verdict is already final; Nano's suggestion
    // is additive reasoning. inferenceSource is logged + surfaced.
    final nanoSuggestion = await AiScanService.instance.nanoTriage(
      result.rawText ?? '',
      result.issues.map((i) => '${i.name}: ${i.reason}').join('; '),
    );
    debugPrint('Nano triage: ${AiScanService.instance.lastInferenceSource} '
        '${nanoSuggestion ?? "(unavailable — DB verdict stands)"}');

    setState(() {
      _result = result;
      _step = _stepCount - 1;
    });

    // Firebase AI Logic deep-check (FR-05): runs after the on-device
    // verdict, only when the triage says it's needed. The service publishes
    // the answer through `cloudResult`, so the result screen keeps listening
    // instead of holding a frozen snapshot.
    if (result.perluCloud && !_cloudDone) {
      _cloudDone = true;
      final text = result.rawText ?? '';
      if (text.isNotEmpty) {
        AiScanService.instance.cloudResult.value = result;
        setState(() => _cloudPhase = CloudPhase.waiting);
        final explanation = await AiScanService.instance
            .runCloudDeepCheck(text, scanId: result.scanId);
        if (!mounted) return;
        setState(() {
          _cloudPhase = explanation == null
              ? CloudPhase.failed
              : CloudPhase.done;
          _result = _result?.copyWith(
            cloudExplanation: explanation,
            cloudDone: explanation != null,
            cloudError: explanation == null
                ? AiScanService.instance.cloudError
                : null,
          );
          AiScanService.instance.cloudResult.value = _result;
        });
      }
    }
    // All three stages are settled: hand off to the result automatically.
    // Requiring a tap on "VIEW EARLY RESULT" after the work finished made the
    // screen look stuck. The button stays as a manual shortcut.
    _autoAdvance();
  }

  /// Push the result once the pipeline settles, unless the user already left
  /// or tapped through themselves.
  void _autoAdvance() {
    if (_autoAdvanced || !mounted) return;
    _autoAdvanced = true;
    _advanceTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted || _result == null) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ResultScreen(result: _result!)),
      );
    });
  }
  /// Step 3 title reflects the real cloud deep-check phase — it must not
  /// keep saying "waiting" once the answer has landed.
  String _cloudStepTitle() => switch (_cloudPhase) {
        CloudPhase.done => t('proc.step3Done'),
        CloudPhase.failed => t('proc.step3Failed'),
        _ => t('proc.step3'),
      };

  /// Sub-step 1 & 3 butuh jumlah bahan dinamis dari hasil scan.
  String _subFor(int i) {
    final count = (_result?.rawText ?? '')
        .split(RegExp(r'[,;\n]'))
        .where((s) => s.trim().isNotEmpty)
        .length;
    if (i == 0) {
      return t.f('proc.step1Sub', {'n': count > 0 ? '$count' : '14'});
    }
    if (i == 2) {
      return t.f('proc.step3Sub', {'n': '$count'});
    }
    return t(_subKeys[i]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tok.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(t('proc.title'),
                      style: tx(
                          size: 14.5,
                          weight: FontWeight.w700,
                          color: Tok.ink)),
                  // Network state is checked for real — never show
                  // "Airplane mode" to a user who is online.
                  chip(
                    text: _online == null
                        ? t('proc.online')
                        : (_online! ? t('proc.online') : t('proc.airplane')),
                    bg: (_online ?? true)
                        ? const Color(0xFFE3F6E9)
                        : const Color(0xFFFFF7E6),
                    fg: (_online ?? true)
                        ? const Color(0xFF0E7A4F)
                        : const Color(0xFF92600A),
                    border: (_online ?? true)
                        ? const Color(0xFFBFE4CD)
                        : Tok.amberBorder,
                  ),
                ],
              ),
            ),

            // product card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: card(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Tok.amberBg,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🍬', style: TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _result?.productName ?? 'Milk Candy — White Rabbit',
                            style: tx(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: Tok.ink),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            _result == null
                                ? 'ingredients photo · 14 items read'
                                : 'NUTRITION INFORMATION · '
                                '${(_result!.rawText ?? '').split(',').length} items read',
                            style: tx(size: 10.5, color: Tok.mut),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // step list
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: List.generate(_stepCount, (i) {
                  final cloudSettled = _cloudPhase ==
                          CloudPhase.done ||
                      _cloudPhase == CloudPhase.failed;
                  final done = i < _step || (i == 2 && cloudSettled);
                  final active = i == _step && !(i == 2 && cloudSettled);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 13),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _StepDot(done: done, active: active),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                i == 2
                                    ? _cloudStepTitle()
                                    : t(_titleKeys[i]),
                                style: tx(
                                  size: 12.5,
                                  weight: FontWeight.w700,
                                  color: Tok.ink,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                _subFor(i),
                                style: tx(
                                    size: 11, color: Tok.mut, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),

            const Spacer(),

            // tombol LIHAT HASIL AWAL (hanya aktif setelah vonis ada)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: primaryBtn(
                t('proc.viewResult'),
                _result == null
                    ? null
                    : () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) =>
                                  ResultScreen(result: _result!)),
                        ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: disclaimer(
                t('proc.disclaimer'),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.done, required this.active});

  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(color: Tok.em, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text('✓',
            style: tx(size: 11, weight: FontWeight.w800, color: Colors.white)),
      );
    }
    if (active) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Tok.em,
          backgroundColor: Color(0xFFD9EADF),
        ),
      );
    }
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Tok.dash, width: 2),
      ),
      alignment: Alignment.center,
      child: Text('·',
          style: tx(size: 14, weight: FontWeight.w800, color: Tok.inkMute)),
    );
  }
}
