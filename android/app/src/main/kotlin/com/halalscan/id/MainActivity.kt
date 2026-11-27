package com.halalscan.id

import android.graphics.BitmapFactory
import android.util.Log
import com.google.firebase.FirebaseApp
import com.google.firebase.ai.FirebaseAI
import com.google.firebase.ai.OnDeviceConfig
import com.google.firebase.ai.InferenceMode
import com.google.firebase.ai.type.GenerativeBackend
import com.google.firebase.ai.type.PublicPreviewAPI
import com.google.firebase.ai.ondevice.FirebaseAIOnDevice
import com.google.firebase.ai.ondevice.OnDeviceModelStatus
import com.google.firebase.ai.ondevice.DownloadStatus
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.io.ByteArrayOutputStream

private const val TAG = "HalalScanHybridAI"
private const val CLOUD_MODEL = "gemini-3.5-flash-lite"

/**
 * Hybrid AI bridge (FR-04/FR-05): Gemini Nano on-device via Firebase AI Logic
 * with automatic cloud fallback (PREFER_ON_DEVICE). OCR + local DB remain the
 * deterministic ground truth; Nano adds on-device reasoning for the triage.
 */
@OptIn(PublicPreviewAPI::class)
object HybridAi {
    const val CHANNEL = "halalscan/hybrid_ai"

    /** Nano status surfaced to Flutter: AVAILABLE/DOWNLOADABLE/DOWNLOADING/UNAVAILABLE. */
    @Volatile var modelStatus: String = "CHECKING"

    fun configure(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "modelStatus" -> result.success(modelStatus)
                "downloadModel" -> {
                    CoroutineScope(Dispatchers.IO).launch { checkAndDownload() }
                    result.success(modelStatus)
                }
                "hybridInference" -> {
                    val ingredients = call.argument<String>("ingredients") ?: ""
                    val localDbFindings = call.argument<String>("findings") ?: ""
                    CoroutineScope(Dispatchers.IO).launch {
                        try {
                            val response = buildModel().generateContent(
                                "You are a halal ingredient triage assistant. " +
                                    "OCR text of the label: $ingredients\n\n" +
                                    "Local additive database findings: $localDbFindings\n\n" +
                                    "Return a short structured verdict suggestion: which " +
                                    "ingredients are risky, doubtful (syubhat), or safe, " +
                                    "and why. Max 120 words. Never give a definitive " +
                                    "halal/haram verdict; recommend official BPJPH " +
                                    "certification for certainty."
                            )
                            val source = response.inferenceSource?.toString() ?: "UNKNOWN"
                            Log.i(TAG, "inferenceSource=$source")
                            kotlinx.coroutines.withContext(Dispatchers.Main) {
                                result.success(mapOf(
                                    "text" to (response.text ?: ""),
                                    "inferenceSource" to source,
                                ))
                            }
                        } catch (e: Exception) {
                            Log.e(TAG, "hybridInference failed", e)
                            kotlinx.coroutines.withContext(Dispatchers.Main) {
                                result.error("HYBRID_AI_ERROR", e.message, null)
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        // Kick off model status check + background download at app start.
        CoroutineScope(Dispatchers.IO).launch { checkAndDownload() }
    }

    private fun buildModel() =
        FirebaseAI.getInstance(FirebaseApp.getInstance(), GenerativeBackend.googleAI())
            .generativeModel(
                modelName = CLOUD_MODEL,
                onDeviceConfig = OnDeviceConfig(mode = InferenceMode.PREFER_ON_DEVICE),
            )

    /** Friendly Meals pattern: check status, download in background if needed. */
    suspend fun checkAndDownload() {
        try {
            val status = FirebaseAIOnDevice.checkStatus()
            modelStatus = when (status) {
                OnDeviceModelStatus.AVAILABLE -> "AVAILABLE"
                OnDeviceModelStatus.DOWNLOADABLE -> "DOWNLOADABLE"
                OnDeviceModelStatus.DOWNLOADING -> "DOWNLOADING"
                else -> "UNAVAILABLE"
            }
            Log.i(TAG, "onDeviceModelStatus=$status")
            when (status) {
                OnDeviceModelStatus.DOWNLOADABLE -> {
                    modelStatus = "DOWNLOADING"
                    FirebaseAIOnDevice.download().collect { dl ->
                        when (dl) {
                            is DownloadStatus.DownloadCompleted -> {
                                modelStatus = "AVAILABLE"
                                Log.i(TAG, "onDeviceModel download complete")
                            }
                            is DownloadStatus.DownloadFailed ->
                                Log.e(TAG, "onDeviceModel download failed: $dl")
                            else -> Log.i(TAG, "onDeviceModel download: $dl")
                        }
                    }
                }
                else -> Unit
            }
        } catch (e: Exception) {
            modelStatus = "UNAVAILABLE"
            Log.e(TAG, "onDeviceModelStatus check failed", e)
        }
    }
}

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        HybridAi.configure(flutterEngine)
    }
}
