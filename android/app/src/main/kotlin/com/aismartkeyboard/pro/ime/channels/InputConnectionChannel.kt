package com.aismartkeyboard.pro.ime.channels

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Dart -> Kotlin only. Dart calls these methods to commit typed text into
 * whatever app currently has focus (WhatsApp, Gmail, etc). The Kotlin IME
 * service supplies the live [android.view.inputmethod.InputConnection] via
 * [currentInputConnectionProvider] since it changes on every focused field.
 *
 * Bound directly to the engine's [BinaryMessenger] — this engine is owned
 * and attached by [com.aismartkeyboard.pro.ime.AiKeyboardService], not
 * registered as a discoverable Flutter plugin, so there's no
 * FlutterPlugin.FlutterPluginBinding involved.
 */
class InputConnectionChannel(
    private val currentInputConnectionProvider: () -> android.view.inputmethod.InputConnection?
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.aismartkeyboard.pro/input"
    }

    private var channel: MethodChannel? = null

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val ic = currentInputConnectionProvider()
        if (ic == null) {
            result.error("NO_INPUT_CONNECTION", "No active input connection", null)
            return
        }

        when (call.method) {
            "commitText" -> {
                val text = call.argument<String>("text") ?: ""
                ic.commitText(text, 1)
                result.success(null)
            }

            "deleteSurroundingText" -> {
                val before = call.argument<Int>("before") ?: 1
                val after = call.argument<Int>("after") ?: 0
                ic.deleteSurroundingText(before, after)
                result.success(null)
            }

            "setComposingText" -> {
                val text = call.argument<String>("text") ?: ""
                ic.setComposingText(text, 1)
                result.success(null)
            }

            "finishComposingText" -> {
                ic.finishComposingText()
                result.success(null)
            }

            "sendEnter" -> {
                // Basic layout uses commitText("\n"); a real "Go/Search/Done"
                // IME-action-aware Enter key arrives with EditorInfo handling
                // in Phase 5 (Keyboard UI) — kept minimal here.
                ic.commitText("\n", 1)
                result.success(null)
            }
            "getTextBeforeCursor" -> {
                val maxLen = call.argument<Int>("maxLength") ?: 300
                val text = ic.getTextBeforeCursor(maxLen, 0)?.toString() ?: ""
                result.success(text)
            }


            else -> result.notImplemented()
        }
    }
}