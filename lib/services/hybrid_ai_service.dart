import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridge ke native Kotlin hybrid AI (Gemini Nano via Firebase AI Logic).
///
/// Nano's role (FR-04): on-device reasoning over OCR text + local DB findings
/// producing a structured verdict suggestion. Local DB stays the deterministic
/// ground truth + offline fallback. Cloud deep-check ([cloudDeepCheck] in
/// ai_scan_service.dart) is unchanged.
class HybridAiService {
  HybridAiService._();

  static const MethodChannel _ch = MethodChannel('halalscan/hybrid_ai');

  static final HybridAiService instance = HybridAiService._();

  /// Nano model status: AVAILABLE / DOWNLOADABLE / DOWNLOADING / UNAVAILABLE.
  String lastStatus = 'CHECKING';

  /// inferenceSource of the last hybrid response: ON_DEVICE / IN_CLOUD.
  String lastInferenceSource = 'UNKNOWN';

  Future<String> modelStatus() async {
    try {
      lastStatus = await _ch.invokeMethod<String>('modelStatus') ?? 'UNKNOWN';
    } on PlatformException {
      lastStatus = 'UNAVAILABLE';
    } on MissingPluginException {
      lastStatus = 'UNAVAILABLE';
    }
    return lastStatus;
  }

  /// Ask native side to start background Nano download (DOWNLOADABLE case).
  Future<void> requestDownload() async {
    try {
      await _ch.invokeMethod('downloadModel');
    } on PlatformException catch (e) {
      debugPrint('Nano download request failed: $e');
    }
  }

  /// On-device triage reasoning. Returns null when Nano unavailable/error —
  /// caller falls back to the deterministic local-DB verdict (unchanged).
  Future<String?> triageReasoning({
    required String ingredientsText,
    required String localDbFindings,
  }) async {
    try {
      final res = await _ch
          .invokeMethod<Map<Object?, Object?>>('hybridInference', {
        'ingredients': ingredientsText,
        'findings': localDbFindings,
      })
          .timeout(const Duration(seconds: 20));
      lastInferenceSource =
          res?['inferenceSource'] as String? ?? 'UNKNOWN';
      debugPrint('hybridInference source=$lastInferenceSource');
      return res?['text'] as String?;
    } catch (e) {
      debugPrint('hybridInference unavailable (local DB verdict stands): $e');
      lastInferenceSource = 'FALLBACK';
      return null;
    }
  }
}
