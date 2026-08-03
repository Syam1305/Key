package com.aismartkeyboard.pro.ime

import android.inputmethodservice.InputMethodService
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputConnection
import com.aismartkeyboard.pro.ime.channels.InputConnectionChannel
import com.aismartkeyboard.pro.ime.channels.KeyboardStateChannel
import com.aismartkeyboard.pro.ime.channels.VoiceRecognitionChannel
import com.aismartkeyboard.pro.ime.channels.TranslationChannel
import com.aismartkeyboard.pro.ime.channels.OcrChannel
import com.aismartkeyboard.pro.ime.channels.SystemChannel
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine

class AiKeyboardService : InputMethodService() {

    private var flutterEngine: FlutterEngine? = null
    private var flutterView: FlutterView? = null

    private val inputConnectionChannel = InputConnectionChannel(
        currentInputConnectionProvider = { currentInputConnection },
        currentEditorInfoProvider = { currentInputEditorInfo },
    )
    private val keyboardStateChannel = KeyboardStateChannel()
    private val voiceRecognitionChannel by lazy { VoiceRecognitionChannel(this) }
    private val translationChannel = TranslationChannel()
    private val ocrChannel by lazy { OcrChannel(this) }
    private val systemChannel by lazy { SystemChannel(this) }

    override fun onCreate() {
        super.onCreate()
        flutterEngine = FlutterEngineProvider.get()
    }

    override fun onCreateInputView(): View {
        val engine = flutterEngine ?: return View(this)

        val view = FlutterView(this)
        view.attachToFlutterEngine(engine)
        KeyboardWindowController.applyStandardHeight(this, view)

        attachChannels(engine)

        flutterView = view
        return view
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

    override fun onStartInputView(info: EditorInfo?, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        keyboardStateChannel.sendKeyboardShown(
            inputType = info?.inputType ?: 0,
            imeAction = info?.imeOptions ?: 0,
            packageName = info?.packageName
        )
    }

    override fun onFinishInputView(finishingInput: Boolean) {
        super.onFinishInputView(finishingInput)
        keyboardStateChannel.sendKeyboardHidden()
    }

    override fun onDestroy() {
        flutterView?.detachFromFlutterEngine()
        inputConnectionChannel.detach()
        keyboardStateChannel.detach()
        voiceRecognitionChannel.detach()
        translationChannel.detach()
        ocrChannel.detach()
        systemChannel.detach()
        super.onDestroy()
    }

    fun activeInputConnection(): InputConnection? = currentInputConnection
}