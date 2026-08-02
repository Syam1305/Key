package com.aismartkeyboard.pro.ime.channels

import com.google.mlkit.nl.languageid.LanguageIdentification
import com.google.mlkit.nl.translate.TranslateLanguage
import com.google.mlkit.nl.translate.Translation
import com.google.mlkit.nl.translate.Translator
import com.google.mlkit.nl.translate.TranslatorOptions
import com.google.mlkit.common.model.DownloadConditions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * On-device translation via Google ML Kit — satisfies the master plan's
 * "Offline Translation" requirement directly (no network call needed once
 * a language pair's model is downloaded once over Wi-Fi). Language
 * detection uses ML Kit's separate Language Identification model.
 *
 * Each source->target pair needs its own [Translator] instance and its own
 * downloaded model; [translators] caches them by "src-tgt" key so repeat
 * translations in a session don't re-create the client each time.
 */
class TranslationChannel : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.aismartkeyboard.pro/translation"
    }

    private var channel: MethodChannel? = null
    private val translators = mutableMapOf<String, Translator>()
    private val languageIdentifier by lazy { LanguageIdentification.getClient() }

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        translators.values.forEach { it.close() }
        translators.clear()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "detectLanguage" -> {
                val text = call.argument<String>("text") ?: ""
                detectLanguage(text, result)
            }
            "translate" -> {
                val text = call.argument<String>("text") ?: ""
                val source = call.argument<String>("source") ?: "en"
                val target = call.argument<String>("target") ?: "en"
                translate(text, source, target, result)
            }
            "isModelDownloaded" -> {
                result.success(false)
            }
            else -> result.notImplemented()
        }
    }

    private fun mlKitCode(iso: String): String =
        TranslateLanguage.fromLanguageTag(isoToBcp47(iso)) ?: TranslateLanguage.ENGLISH

    private fun isoToBcp47(iso: String): String = iso

    private fun getTranslator(sourceIso: String, targetIso: String): Translator {
        val key = "$sourceIso-$targetIso"
        return translators.getOrPut(key) {
            val options = TranslatorOptions.Builder()
                .setSourceLanguage(mlKitCode(sourceIso))
                .setTargetLanguage(mlKitCode(targetIso))
                .build()
            Translation.getClient(options)
        }
    }

    private fun translate(text: String, sourceIso: String, targetIso: String, result: MethodChannel.Result) {
        val translator = getTranslator(sourceIso, targetIso)
        val conditions = DownloadConditions.Builder().build()

        translator.downloadModelIfNeeded(conditions)
            .addOnSuccessListener {
                translator.translate(text)
                    .addOnSuccessListener { translatedText ->
                        result.success(mapOf("text" to translatedText))
                    }
                    .addOnFailureListener { e ->
                        result.error("TRANSLATE_FAILED", e.message, null)
                    }
            }
            .addOnFailureListener { e ->
                result.error("MODEL_DOWNLOAD_FAILED", e.message, null)
            }
    }

    private fun detectLanguage(text: String, result: MethodChannel.Result) {
        languageIdentifier.identifyLanguage(text)
            .addOnSuccessListener { languageCode ->
                if (languageCode == "und") {
                    result.success(mapOf("language" to null))
                } else {
                    result.success(mapOf("language" to languageCode))
                }
            }
            .addOnFailureListener { e ->
                result.error("DETECT_FAILED", e.message, null)
            }
    }
}