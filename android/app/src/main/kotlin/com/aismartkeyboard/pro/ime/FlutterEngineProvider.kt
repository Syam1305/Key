package com.aismartkeyboard.pro.ime

import android.content.Context
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

object FlutterEngineProvider {

    private const val TAG = "IME_DEBUG"

    const val ENGINE_ID = "keyboard_engine"

    private const val DART_ENTRYPOINT = "keyboardMain"

    fun warmUp(context: Context) {

        val cache = FlutterEngineCache.getInstance()

        val existing = cache.get(ENGINE_ID)

        if (existing != null) {
            Log.d(TAG, "[IME] FlutterEngine already exists")
            return
        }

        Log.d(TAG, "[IME] Creating keyboard FlutterEngine")

        val engine = FlutterEngine(context.applicationContext)

        Log.d(
            TAG,
            "[IME] Executing Dart entrypoint: $DART_ENTRYPOINT"
        )

        val defaultEntrypoint =
            DartExecutor.DartEntrypoint.createDefault()

        val keyboardEntrypoint = DartExecutor.DartEntrypoint(
            defaultEntrypoint.pathToBundle,
            DART_ENTRYPOINT
        )

        engine.dartExecutor.executeDartEntrypoint(
            keyboardEntrypoint
        )

        Log.d(
            TAG,
            "[IME] Dart entrypoint execution requested"
        )

        cache.put(
            ENGINE_ID,
            engine
        )

        Log.d(
            TAG,
            "[IME] FlutterEngine cached"
        )
    }

    fun get(): FlutterEngine? {

        val engine =
            FlutterEngineCache.getInstance().get(ENGINE_ID)

        Log.d(
            TAG,
            "[IME] FlutterEngine retrieved: ${engine != null}"
        )

        if (engine != null) {
            Log.d(
                TAG,
                "[IME] Dart executing: " +
                    engine.dartExecutor.isExecutingDart
            )
        }

        return engine
    }
}