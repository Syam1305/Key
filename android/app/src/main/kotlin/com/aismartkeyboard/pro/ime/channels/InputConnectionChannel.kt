package com.aismartkeyboard.pro.ime.channels

import android.text.InputType
import android.util.Log
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputConnection
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Handles Dart -> Android IME text input operations.
 *
 * Flutter keyboard UI calls this channel to:
 * - Commit normal text
 * - Set composing text
 * - Finish composing text
 * - Delete surrounding text
 * - Send Enter / editor actions
 * - Read text around the cursor
 * - Delete all text
 *
 * The actual InputConnection is supplied dynamically by
 * AiKeyboardService because the active InputConnection changes
 * whenever the user focuses a different text field.
 */
class InputConnectionChannel(
    private val currentInputConnectionProvider: () -> InputConnection?,
    private val currentEditorInfoProvider: () -> EditorInfo?,
) : MethodChannel.MethodCallHandler {

    companion object {

        const val CHANNEL_NAME = "com.aismartkeyboard.pro/input"

        private const val TAG = "IME_INPUT"

        /**
         * IME actions that mean:
         *
         * "Submit this field"
         *
         * rather than:
         *
         * "Insert a newline"
         */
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

    /**
     * Attach this channel to the running Flutter engine.
     */
    fun attach(messenger: BinaryMessenger) {

        Log.d(
            TAG,
            "Attaching MethodChannel: $CHANNEL_NAME"
        )

        channel = MethodChannel(
            messenger,
            CHANNEL_NAME
        ).also {
            it.setMethodCallHandler(this)
        }

        Log.d(TAG, "InputConnectionChannel attached")
    }

    /**
     * Detach the channel when the IME is destroyed.
     */
    fun detach() {

        Log.d(TAG, "Detaching InputConnectionChannel")

        channel?.setMethodCallHandler(null)
        channel = null
    }

    /**
     * Receives method calls from Flutter.
     */
    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result
    ) {

        Log.d(
            TAG,
            "Method received: ${call.method}"
        )

        /*
         * Always obtain the CURRENT InputConnection.
         *
         * Do not cache InputConnection because it can change
         * when the user switches between text fields/apps.
         */
        val inputConnection =
            currentInputConnectionProvider()

        if (inputConnection == null) {

            Log.e(
                TAG,
                "No active InputConnection for method=${call.method}"
            )

            result.error(
                "NO_INPUT_CONNECTION",
                "No active input connection",
                null
            )

            return
        }

        try {

            when (call.method) {

                // ---------------------------------------------------------
                // COMMIT TEXT
                // ---------------------------------------------------------

                "commitText" -> {

                    val text =
                        call.argument<String>("text") ?: ""

                    Log.d(
                        TAG,
                        "commitText: '${logSafeText(text)}'"
                    )

                    val success =
                        inputConnection.commitText(
                            text,
                            1
                        )

                    Log.d(
                        TAG,
                        "commitText result=$success"
                    )

                    result.success(null)
                }

                // ---------------------------------------------------------
                // SET COMPOSING TEXT
                // ---------------------------------------------------------

                "setComposingText" -> {

                    val text =
                        call.argument<String>("text") ?: ""

                    Log.d(
                        TAG,
                        "setComposingText: '${logSafeText(text)}'"
                    )

                    val success =
                        inputConnection.setComposingText(
                            text,
                            1
                        )

                    Log.d(
                        TAG,
                        "setComposingText result=$success"
                    )

                    result.success(null)
                }

                // ---------------------------------------------------------
                // FINISH COMPOSING TEXT
                // ---------------------------------------------------------

                "finishComposingText" -> {

                    Log.d(
                        TAG,
                        "finishComposingText"
                    )

                    val success =
                        inputConnection.finishComposingText()

                    Log.d(
                        TAG,
                        "finishComposingText result=$success"
                    )

                    result.success(null)
                }

                // ---------------------------------------------------------
                // DELETE SURROUNDING TEXT
                // ---------------------------------------------------------

                "deleteSurroundingText" -> {

                    val before =
                        (call.argument<Int>("before") ?: 1)
                            .coerceAtLeast(0)

                    val after =
                        (call.argument<Int>("after") ?: 0)
                            .coerceAtLeast(0)

                    Log.d(
                        TAG,
                        "deleteSurroundingText: " +
                            "before=$before, after=$after"
                    )

                    val success =
                        inputConnection.deleteSurroundingText(
                            before,
                            after
                        )

                    Log.d(
                        TAG,
                        "deleteSurroundingText result=$success"
                    )

                    result.success(null)
                }

                // ---------------------------------------------------------
                // SEND ENTER
                // ---------------------------------------------------------

                "sendEnter" -> {

                    Log.d(
                        TAG,
                        "sendEnter"
                    )

                    val resultValue =
                        sendEnterAction(inputConnection)

                    Log.d(
                        TAG,
                        "sendEnter result=$resultValue"
                    )

                    result.success(resultValue)
                }

                // ---------------------------------------------------------
                // GET TEXT BEFORE CURSOR
                // ---------------------------------------------------------

                "getTextBeforeCursor" -> {

                    val maxLength =
                        (call.argument<Int>("maxLength") ?: 300)
                            .coerceAtLeast(0)

                    Log.d(
                        TAG,
                        "getTextBeforeCursor: maxLength=$maxLength"
                    )

                    val text =
                        inputConnection
                            .getTextBeforeCursor(
                                maxLength,
                                0
                            )
                            ?.toString()
                            ?: ""

                    Log.d(
                        TAG,
                        "getTextBeforeCursor resultLength=${text.length}"
                    )

                    result.success(text)
                }

                // ---------------------------------------------------------
                // GET TEXT AFTER CURSOR
                // ---------------------------------------------------------

                "getTextAfterCursor" -> {

                    val maxLength =
                        (call.argument<Int>("maxLength") ?: 300)
                            .coerceAtLeast(0)

                    Log.d(
                        TAG,
                        "getTextAfterCursor: maxLength=$maxLength"
                    )

                    val text =
                        inputConnection
                            .getTextAfterCursor(
                                maxLength,
                                0
                            )
                            ?.toString()
                            ?: ""

                    Log.d(
                        TAG,
                        "getTextAfterCursor resultLength=${text.length}"
                    )

                    result.success(text)
                }

                // ---------------------------------------------------------
                // DELETE ALL
                // ---------------------------------------------------------

                "deleteAll" -> {

                    Log.d(
                        TAG,
                        "deleteAll"
                    )

                    val before =
                        inputConnection
                            .getTextBeforeCursor(
                                4000,
                                0
                            )
                            ?.length
                            ?: 0

                    val after =
                        inputConnection
                            .getTextAfterCursor(
                                4000,
                                0
                            )
                            ?.length
                            ?: 0

                    Log.d(
                        TAG,
                        "deleteAll: before=$before, after=$after"
                    )

                    if (before > 0 || after > 0) {

                        val success =
                            inputConnection.deleteSurroundingText(
                                before,
                                after
                            )

                        Log.d(
                            TAG,
                            "deleteAll result=$success"
                        )
                    }

                    result.success(null)
                }

                // ---------------------------------------------------------
                // UNKNOWN METHOD
                // ---------------------------------------------------------

                else -> {

                    Log.w(
                        TAG,
                        "Unknown InputConnection method: ${call.method}"
                    )

                    result.notImplemented()
                }
            }

        } catch (e: Exception) {

            /*
             * Protect the Flutter MethodChannel from an unexpected
             * InputConnection exception.
             */
            Log.e(
                TAG,
                "InputConnection error in method=${call.method}",
                e
            )

            result.error(
                "INPUT_CONNECTION_ERROR",
                e.message ?: "InputConnection operation failed",
                null
            )
        }
    }

    /**
     * Handles Enter according to the target application's EditorInfo.
     *
     * Examples:
     *
     * Search field  -> IME_ACTION_SEARCH
     * Login field   -> IME_ACTION_DONE
     * Chat field    -> IME_ACTION_SEND
     * URL field     -> IME_ACTION_GO
     *
     * Multiline fields fall back to inserting a newline.
     */
    private fun sendEnterAction(
        inputConnection: InputConnection
    ): String {

        val editorInfo =
            currentEditorInfoProvider()

        val imeOptions =
            editorInfo?.imeOptions
                ?: EditorInfo.IME_ACTION_UNSPECIFIED

        val action =
            imeOptions and EditorInfo.IME_MASK_ACTION

        val isMultiline =
            editorInfo != null &&
                (
                    editorInfo.inputType and
                        InputType.TYPE_TEXT_FLAG_MULTI_LINE
                    ) != 0

        val noEnterAction =
            editorInfo != null &&
                (
                    editorInfo.imeOptions and
                        EditorInfo.IME_FLAG_NO_ENTER_ACTION
                    ) != 0

        Log.d(
            TAG,
            "sendEnterAction: " +
                "action=$action, " +
                "isMultiline=$isMultiline, " +
                "noEnterAction=$noEnterAction, " +
                "package=${editorInfo?.packageName}"
        )

        return if (
            !isMultiline &&
            !noEnterAction &&
            SUBMIT_ACTIONS.contains(action)
        ) {

            Log.d(
                TAG,
                "Performing editor action: $action"
            )

            val success =
                inputConnection.performEditorAction(
                    action
                )

            Log.d(
                TAG,
                "performEditorAction result=$success"
            )

            "action"

        } else {

            Log.d(
                TAG,
                "Inserting newline"
            )

            val success =
                inputConnection.commitText(
                    "\n",
                    1
                )

            Log.d(
                TAG,
                "newline commit result=$success"
            )

            "newline"
        }
    }

    /**
     * Makes log output easier to read while keeping newline
     * characters visible.
     */
    private fun logSafeText(
        text: String
    ): String {

        return text
            .replace("\n", "\\n")
            .replace("\r", "\\r")
            .replace("\t", "\\t")
    }
}