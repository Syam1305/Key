package com.aismartkeyboard.pro

import android.app.Application
import com.aismartkeyboard.pro.ime.FlutterEngineProvider

/**
 * Pre-warms the keyboard's FlutterEngine at process start so the IME never
 * pays cold-engine-start cost when the system first shows it (see Phase 1's
 * Android IME architecture doc: "Engine Lifecycle Strategy").
 *
 * flutter create generates its own Application/MainApplication — replace
 * that generated file's contents with this, and point
 * android/app/src/main/AndroidManifest.xml's <application android:name=...>
 * at "com.aismartkeyboard.pro.KeyboardApplication".
 */
class KeyboardApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        FlutterEngineProvider.warmUp(this)
    }
}