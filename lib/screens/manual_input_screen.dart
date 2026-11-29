import 'dart:async' show unawaited;

import 'package:flutter/material.dart';

import '../services/ai_scan_service.dart';
import '../services/l10n.dart';
import 'result_screen.dart';

/// Layar input manual (FR-01 fallback): ketik daftar komposisi.
/// Triase on-device via [AiScanService.scanFromText].
class ManualInputScreen extends StatefulWidget {
  const ManualInputScreen({super.key});

  @override
  State<ManualInputScreen> createState() => _ManualInputScreenState();
}

class _ManualInputScreenState extends State<ManualInputScreen> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(t('manual.empty')),
      ));
      return;
    }
    setState(() => _busy = true);
    final result = AiScanService.instance.scanFromText(text);
    // Publish the live result BEFORE navigating, then fire the cloud
    // deep-check so the result screen (appearing right after) picks up the
    // explanation as soon as it lands. Manual input previously never called
    // the cloud path at all, so its pending hint could never resolve.
    AiScanService.instance.cloudResult.value = result;
    if (result.perluCloud) {
      AiScanService.instance
          .runCloudDeepCheck(result.rawText ?? text, scanId: result.scanId);
    }
    // On-device Nano triage must run on this path too: judges exercise manual
    // entry, and a hybrid badge that only appears after a camera scan reads as
    // half-wired. Fire it before navigating so lastInferenceSource is set when
    // the result screen first builds; the DB verdict is already final, so a
    // null answer (Nano unavailable) is harmless.
    unawaited(AiScanService.instance.nanoTriage(
      result.rawText ?? text,
      result.issues.map((i) => '${i.name}: ${i.reason}').join('; '),
    ));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          t('manual.title'),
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                t('manual.hint'),
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF5C6B62),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _controller,
                maxLines: 10,
                minLines: 6,
                enabled: !_busy,
                style: const TextStyle(fontSize: 13.5, height: 1.5),
                decoration: InputDecoration(
                  hintText: t('manual.placeholder'),
                  hintStyle: const TextStyle(
                      fontSize: 12.5, color: Color(0xFF9AA39C)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E2D8)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: Color(0xFF0C6B44), width: 1.6),
                  ),
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : _submit,
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check, size: 19),
                  label: Text(
                    _busy ? 'Menganalisis...' : 'Analisis',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0C6B44),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF0C6B44)
                        .withValues(alpha: 0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}