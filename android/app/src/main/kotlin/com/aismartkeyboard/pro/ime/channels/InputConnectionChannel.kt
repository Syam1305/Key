package com.aismartkeyboard.pro.ime.channels

import android.text.InputType
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputConnection
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Dart -> Kotlin only. Dart calls these methods to commit typed text into
 * whatever app currently has focus (WhatsApp, Gmail, etc). The Kotlin IME
 * service supplies the live [InputConnection] via
 * [currentInputConnectionProvider] since it changes on every focused field,
 * and the live [EditorInfo] via [currentEditorInfoProvider] so `sendEnter`
 * can honor the host app's requested IME action (Go/Search/Send/Next/Done)
 * instead of always inserting a literal newline.
 *
 * Bound directly to the engine's [BinaryMessenger] — this engine is owned
 * and attached by [com.aismartkeyboard.pro.ime.AiKeyboardService], not
 * registered as a discoverable Flutter plugin, so there's no
 * FlutterPlugin.FlutterPluginBinding involved.
 */
class InputConnectionChannel(
    private val currentInputConnectionProvider: () -> InputConnection?,
    private val currentEditorInfoProvider: () -> EditorInfo?,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.aismartkeyboard.pro/input"

        /** IME actions that mean "submit this field", not "insert a newline". */
        private val SUBMIT_ACTIONS = setOf(
            EditorInfo.IME_ACTION_GO,
            EditorInfo.IME_ACTION_SEARCH,
            EditorInfo.IME_ACTION_SEND,
            EditorInfo.IME_ACTION_NEXT,
            EditorInfo.IME_ACTION_DONE,
            EditorInfo.IME_ACTION_PREVIOUS,
        )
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
                result.success(sendEnterAction(ic))
            }

            "getTextBeforeCursor" -> {
                val maxLen = call.argument<Int>("maxLength") ?: 300
                val text = ic.getTextBeforeCursor(maxLen, 0)?.toString() ?: ""
                result.success(text)
            }


            "getTextAfterCursor" -> {
                val maxLen = call.argument<Int>("maxLength") ?: 300
                val text = ic.getTextAfterCursor(maxLen, 0)?.toString() ?: ""
                result.success(text)
            }

            "deleteAll" -> {
                val before = ic.getTextBeforeCursor(4000, 0)?.length ?: 0
                val after = ic.getTextAfterCursor(4000, 0)?.length ?: 0
                if (before > 0 || after > 0) {
                    ic.deleteSurroundingText(before, after)
                }
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    /**
     * Real-IME Enter behavior: if the focused field is single-line and
     * declared a submit-style IME action (search box "Go", login field
     * "Done", chat composer "Send", etc.), perform that action instead of
     * inserting "\n" — matching what Gboard/SwiftKey do and what the host
     * app expects. Multi-line fields (chat apps with no explicit action,
     * notes apps) fall back to a literal newline, as before.
     *
     * Returns "action" or "newline" so the Dart side can log/verify which
     * path was taken without needing a second round-trip.
     */
    private fun sendEnterAction(ic: InputConnection): String {
        val info = currentEditorInfoProvider()
        val action = (info?.imeOptions ?: EditorInfo.IME_ACTION_UNSPECIFIED) and
            EditorInfo.IME_MASK_ACTION
        val isMultiline = info != null &&
            (info.inputType and InputType.TYPE_TEXT_FLAG_MULTI_LINE) != 0
        val noEnterFlag = info != null &&
            (info.imeOptions and EditorInfo.IME_FLAG_NO_ENTER_ACTION) != 0

        return if (!isMultiline && !noEnterFlag && SUBMIT_ACTIONS.contains(action)) {
            ic.performEditorAction(action)
            "action"
        } else {
            ic.commitText("\n", 1)
            "newline"
        }
    }
}