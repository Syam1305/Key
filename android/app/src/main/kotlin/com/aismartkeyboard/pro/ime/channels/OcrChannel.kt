package com.aismartkeyboard.pro.ime.channels

import android.content.Context
import android.content.Intent
import com.aismartkeyboard.pro.ocr.OcrCaptureActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Launches OcrCaptureActivity and relays OCR results back to Flutter.
 */
class OcrChannel(
    private val context: Context
) : MethodChannel.MethodCallHandler {

    companion object {

        const val METHOD_CHANNEL_NAME =
            "com.aismartkeyboard.pro/ocr"

        const val EVENT_CHANNEL_NAME =
            "com.aismartkeyboard.pro/ocr_events"

        private var sink: EventChannel.EventSink? = null

        fun emitResult(text: String) {
            sink?.success(
                mapOf(
                    "event" to "result",
                    "text" to text
                )
            )
        }

        fun emitError(message: String) {
            sink?.success(
                mapOf(
                    "event" to "error",
                    "message" to message
                )
            )
        }

        fun emitCancelled() {
            sink?.success(
                mapOf(
                    "event" to "cancelled"
                )
            )
        }
    }

    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null

    fun attach(messenger: BinaryMessenger) {

        methodChannel =
            MethodChannel(
                messenger,
                METHOD_CHANNEL_NAME
            ).also {
                it.setMethodCallHandler(this)
            }

        eventChannel =
            EventChannel(
                messenger,
                EVENT_CHANNEL_NAME
            ).also {
                it.setStreamHandler(
                    object : EventChannel.StreamHandler {

                        override fun onListen(
                            arguments: Any?,
                            events: EventChannel.EventSink?
                        ) {
                            sink = events
                        }

                        override fun onCancel(arguments: Any?) {
                            sink = null
                        }
                    }
                )
            }
    }

    fun detach() {
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null

        eventChannel?.setStreamHandler(null)
        eventChannel = null
    }

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result
    ) {

        when (call.method) {

            "captureFromCamera" -> {

                val script =
                    call.argument<String>("script")
                        ?: OcrCaptureActivity.SCRIPT_LATIN

                launchCapture(
                    OcrCaptureActivity.MODE_CAMERA,
                    script
                )

                result.success(null)
            }

            "pickFromGallery" -> {

                val script =
                    call.argument<String>("script")
                        ?: OcrCaptureActivity.SCRIPT_LATIN

                launchCapture(
                    OcrCaptureActivity.MODE_GALLERY,
                    script
                )

                result.success(null)
            }

            else -> {
                result.notImplemented()
            }
        }
    }

    private fun launchCapture(
        mode: String,
        script: String
    ) {

        val intent =
            Intent(
                context,
                OcrCaptureActivity::class.java
            ).apply {

                putExtra(
                    OcrCaptureActivity.EXTRA_MODE,
                    mode
                )

                putExtra(
                    OcrCaptureActivity.EXTRA_SCRIPT,
                    script
                )

                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS)
            }

        context.startActivity(intent)
    }
}