package com.aismartkeyboard.pro.ime.channels

import android.content.Context
import android.content.Intent
import android.speech.tts.TextToSpeech
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class SystemChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.aismartkeyboard.pro/system"
    }

    private var channel: MethodChannel? = null
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingUtterance: String? = null

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        tts?.stop()
        tts?.shutdown()
        tts = null
        ttsReady = false
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "speak" -> {
                val text = call.argument<String>("text") ?: ""
                speak(text)
                result.success(null)
            }
            "stopSpeaking" -> {
                tts?.stop()
                result.success(null)
            }
            "shareText" -> {
                val text = call.argument<String>("text") ?: ""
                shareText(text)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun speak(text: String) {
        if (text.isBlank()) return

        val engine = tts
        if (engine == null) {
            pendingUtterance = text
            tts = TextToSpeech(context) { status ->
                ttsReady = status == TextToSpeech.SUCCESS
                if (ttsReady) {
                    tts?.language = Locale.getDefault()
                    pendingUtterance?.let { speakNow(it) }
                    pendingUtterance = null
                }
            }
            return
        }

        if (ttsReady) speakNow(text) else pendingUtterance = text
    }

    private fun speakNow(text: String) {
        tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "ocr_utterance")
    }

    private fun shareText(text: String) {
        if (text.isBlank()) return
        val sendIntent = Intent(Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(Intent.EXTRA_TEXT, text)
        }
        val chooser = Intent.createChooser(sendIntent, null).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(chooser)
    }
}