package com.aismartkeyboard.pro.ime

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * Owns the single long-lived FlutterEngine used by the keyboard. Created
 * once in [KeyboardApplication.onCreate] and fetched from
 * [FlutterEngineCache] every time the IME shows — never recreated per
 * keyboard show/hide. This is the #1 lever for keyboard pop-up latency
 * (see Phase 1 architecture doc).
 *
 * Runs the `keyboardMain` Dart entrypoint (lib/keyboard_entry.dart), which
 * is a *different* entrypoint from the companion app's `main()` — the two
 * are entirely separate Flutter engines/UIs, only sharing Dart source via
 * shared packages, not a shared running engine.
 */
object FlutterEngineProvider {
    const val ENGINE_ID = "keyboard_engine"
    private const val DART_ENTRYPOINT = "keyboardMain"

    fun warmUp(context: Context) {
        if (FlutterEngineCache.getInstance().get(ENGINE_ID) != null) return

        val engine = FlutterEngine(context)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint.createDefault().let {
                DartExecutor.DartEntrypoint(it.pathToBundle, DART_ENTRYPOINT)
            }
        )
        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
    }

    fun get(): FlutterEngine? = FlutterEngineCache.getInstance().get(ENGINE_ID)
}