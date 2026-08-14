package com.aismartkeyboard.pro.ime

import android.inputmethodservice.InputMethodService
import android.util.Log
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputConnection
import android.widget.FrameLayout

import com.aismartkeyboard.pro.ime.channels.InputConnectionChannel
import com.aismartkeyboard.pro.ime.channels.KeyboardStateChannel
import com.aismartkeyboard.pro.ime.channels.VoiceRecognitionChannel
import com.aismartkeyboard.pro.ime.channels.TranslationChannel
import com.aismartkeyboard.pro.ime.channels.OcrChannel
import com.aismartkeyboard.pro.ime.channels.SystemChannel

import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine

class AiKeyboardService : InputMethodService() {

    private val TAG = "IME_DEBUG"

    private var flutterEngine: FlutterEngine? = null
    private var flutterView: FlutterView? = null
    private var keyboardContainer: FrameLayout? = null

    private val inputConnectionChannel = InputConnectionChannel(
        currentInputConnectionProvider = { currentInputConnection },
        currentEditorInfoProvider = { currentInputEditorInfo },
    )

    private val keyboardStateChannel = KeyboardStateChannel()

    private val voiceRecognitionChannel by lazy {
        VoiceRecognitionChannel(this)
    }

    private val translationChannel = TranslationChannel()

    private val ocrChannel by lazy {
        OcrChannel(this)
    }

    private val systemChannel by lazy {
        SystemChannel(this)
    }

    override fun onCreate() {
        super.onCreate()

        Log.d(TAG, "[IME] AiKeyboardService.onCreate")

        flutterEngine = FlutterEngineProvider.get()

        Log.d(
            TAG,
            "[IME] FlutterEngine obtained: ${flutterEngine != null}"
        )
    }

    override fun onEvaluateFullscreenMode(): Boolean = false

    override fun onCreateInputView(): View {

        Log.d(TAG, "[IME] onCreateInputView called")

        val engine = flutterEngine

        if (engine == null) {
            Log.e(TAG, "[IME] FlutterEngine is NULL!")
            return View(this)
        }

        Log.d(
            TAG,
            "[IME] FlutterEngine.isRunning: " +
                engine.dartExecutor.isExecutingDart
        )

        /*
         * Root container for the Flutter keyboard.
         *
         * The IME receives the container instead of the FlutterView
         * directly. This gives Android a stable parent whose dimensions
         * can be controlled independently from Flutter rendering.
         */
        val container = KeyboardWindowController.createInputViewContainer(this)

        Log.d(
            TAG,
            "[IME] Keyboard container created: " +
                "width=MATCH_PARENT, height=${KeyboardWindowController.standardHeightPx(this)}"
        )

        /*
         * Create FlutterView.
         */
        val view = FlutterView(this)

        Log.d(TAG, "[IME] FlutterView created")

        /*
         * FlutterView fills the keyboard container.
         */
        val flutterParams = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        )

        view.layoutParams = flutterParams

        /*
         * Attach FlutterView to the already-running engine.
         */
        view.attachToFlutterEngine(engine)

        Log.d(TAG, "[IME] FlutterView attached to engine")

        /*
         * Add FlutterView to the container.
         */
        container.addView(view)

        Log.d(TAG, "[IME] FlutterView added to container")

        /*
         * Attach platform channels.
         */
        attachChannels(engine)

        Log.d(TAG, "[IME] Channels attached")

        flutterView = view
        keyboardContainer = container

        /*
         * Log dimensions after Android performs layout.
         */
        container.post {

            Log.d(
                TAG,
                "[IME] CONTAINER AFTER LAYOUT: " +
                    "${container.width}x${container.height}, " +
                    "measured=${container.measuredWidth}x" +
                    "${container.measuredHeight}"
            )

            Log.d(
                TAG,
                "[IME] FLUTTER VIEW AFTER LAYOUT: " +
                    "${view.width}x${view.height}, " +
                    "measured=${view.measuredWidth}x" +
                    "${view.measuredHeight}"
            )
        }

        Log.d(
            TAG,
            "[IME] onCreateInputView completed"
        )

        return container
    }

    private fun dpToPx(dp: Int): Int {
        return (dp * resources.displayMetrics.density).toInt()
    }

    private fun attachChannels(engine: FlutterEngine) {

        val messenger = engine.dartExecutor.binaryMessenger

        inputConnectionChannel.attach(messenger)
        keyboardStateChannel.attach(messenger)
        voiceRecognitionChannel.attach(messenger)
        translationChannel.attach(messenger)
        ocrChannel.attach(messenger)
        systemChannel.attach(messenger)
    }

    override fun onStartInputView(
        info: EditorInfo?,
        restarting: Boolean
    ) {

        super.onStartInputView(info, restarting)

        keyboardStateChannel.sendKeyboardShown(
            inputType = info?.inputType ?: 0,
            imeAction = info?.imeOptions ?: 0,
            packageName = info?.packageName
        )
    }

    override fun onFinishInputView(
        finishingInput: Boolean
    ) {

        super.onFinishInputView(finishingInput)

        keyboardStateChannel.sendKeyboardHidden()
    }

    override fun onDestroy() {

        flutterView?.detachFromFlutterEngine()

        flutterView = null
        keyboardContainer = null

        inputConnectionChannel.detach()
        keyboardStateChannel.detach()
        voiceRecognitionChannel.detach()
        translationChannel.detach()
        ocrChannel.detach()
        systemChannel.detach()

        super.onDestroy()
    }

    fun activeInputConnection(): InputConnection? {
        return currentInputConnection
    }
}