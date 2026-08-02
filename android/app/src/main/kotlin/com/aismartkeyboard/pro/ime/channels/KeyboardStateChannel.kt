package com.aismartkeyboard.pro.ime.channels

import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel

/**
 * Kotlin -> Dart only. Fires when the keyboard is shown/hidden and passes
 * basic editor context (input type, package name of the host app) so the
 * Dart side can, e.g., disable AI suggestions in password fields (see
 * Phase 1 doc: "Privacy Boundary").
 */
class KeyboardStateChannel {

    companion object {
        const val CHANNEL_NAME = "com.aismartkeyboard.pro/state"
    }

    private var channel: EventChannel? = null
    private var sink: EventChannel.EventSink? = null

    fun attach(messenger: BinaryMessenger) {
        channel = EventChannel(messenger, CHANNEL_NAME).also {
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
        channel?.setStreamHandler(null)
        channel = null
        sink = null
    }

    fun sendKeyboardShown(inputType: Int, imeAction: Int, packageName: String?) {
        sink?.success(
            mapOf(
                "event" to "keyboard_shown",
                "inputType" to inputType,
                "imeAction" to imeAction,
                "hostPackage" to packageName,
            )
        )
    }

    fun sendKeyboardHidden() {
        sink?.success(mapOf("event" to "keyboard_hidden"))
    }
}