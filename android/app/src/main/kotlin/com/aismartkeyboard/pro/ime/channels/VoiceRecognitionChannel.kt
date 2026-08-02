package com.aismartkeyboard.pro.ime.channels

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Bridges Android's on-device `SpeechRecognizer` to Dart. An IME service
 * has no Activity to launch `RecognizerIntent` for a result, so this uses
 * `SpeechRecognizer.createSpeechRecognizer(context)` directly with a
 * `RecognitionListener` — the standard approach for voice typing inside a
 * keyboard (no dialog, continuous partial results streamed back).
 *
 * Mic permission (RECORD_AUDIO) cannot be requested from a Service — there
 * is no window to show a system permission dialog from. If it isn't
 * already granted, [startListening] immediately emits a
 * `permission_required` event instead of trying to listen; the companion
 * app is responsible for requesting the runtime permission (see
 * Phase 6 README) since it *does* have an Activity to request from.
 */
class VoiceRecognitionChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val METHOD_CHANNEL_NAME = "com.aismartkeyboard.pro/voice"
        const val EVENT_CHANNEL_NAME = "com.aismartkeyboard.pro/voice_events"
    }

    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var sink: EventChannel.EventSink? = null
    private var recognizer: SpeechRecognizer? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    fun attach(messenger: BinaryMessenger) {
        methodChannel = MethodChannel(messenger, METHOD_CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
        eventChannel = EventChannel(messenger, EVENT_CHANNEL_NAME).also {
            it.setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    sink = events
                }

                override fun onCancel(arguments: Any?) {
                    sink = null
                }
            })
        }
    }

    fun detach() {
        stopListening()
        recognizer?.destroy()
        recognizer = null
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        eventChannel?.setStreamHandler(null)
        eventChannel = null
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startListening" -> {
                startListening()
                result.success(null)
            }
            "stopListening" -> {
                stopListening()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun hasMicPermission(): Boolean =
        ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED

    private fun startListening() {
        if (!hasMicPermission()) {
            sink?.success(mapOf("event" to "permission_required"))
            return
        }
        if (!SpeechRecognizer.isRecognitionAvailable(context)) {
            sink?.success(mapOf("event" to "error", "message" to "Speech recognition unavailable on this device"))
            return
        }

        mainHandler.post {
            recognizer?.destroy()
            recognizer = SpeechRecognizer.createSpeechRecognizer(context).apply {
                setRecognitionListener(listener)
            }

            val intent = android.content.Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-US") // Phase 6 ships English only; see README
            }
            recognizer?.startListening(intent)
            sink?.success(mapOf("event" to "listening_started"))
        }
    }

    private fun stopListening() {
        mainHandler.post {
            recognizer?.stopListening()
        }
    }

    private val listener = object : RecognitionListener {
        override fun onReadyForSpeech(params: Bundle?) {}
        override fun onBeginningOfSpeech() {}
        override fun onRmsChanged(rmsdB: Float) {
            sink?.success(mapOf("event" to "rms_changed", "level" to rmsdB))
        }
        override fun onBufferReceived(buffer: ByteArray?) {}

        override fun onEndOfSpeech() {
            sink?.success(mapOf("event" to "listening_stopped"))
        }

        override fun onError(error: Int) {
            sink?.success(mapOf("event" to "error", "message" to errorMessage(error)))
        }

        override fun onResults(results: Bundle?) {
            val text = results
                ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                ?.firstOrNull() ?: ""
            sink?.success(mapOf("event" to "final_result", "text" to text))
        }

        override fun onPartialResults(partialResults: Bundle?) {
            val text = partialResults
                ?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                ?.firstOrNull() ?: ""
            sink?.success(mapOf("event" to "partial_result", "text" to text))
        }

        override fun onEvent(eventType: Int, params: Bundle?) {}

        private fun errorMessage(error: Int): String = when (error) {
            SpeechRecognizer.ERROR_AUDIO -> "Audio recording error"
            SpeechRecognizer.ERROR_NO_MATCH -> "Didn't catch that"
            SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> "No speech detected"
            SpeechRecognizer.ERROR_NETWORK -> "Network error"
            SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> "Microphone permission required"
            else -> "Voice recognition error"
        }
    }
}