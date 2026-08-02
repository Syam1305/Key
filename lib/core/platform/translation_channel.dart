import 'package:flutter/services.dart';

/// Dart-side mirror of `TranslationChannel.kt`. Only file allowed to
/// reference the raw channel name, matching [ImeChannel]/[VoiceChannel].
class TranslationChannel {
  TranslationChannel._();

  static const _channel = MethodChannel('com.aismartkeyboard.pro/translation');

  /// Returns the detected ISO 639-1 code, or `null` if undetectable.
  static Future<String?> detectLanguage(String text) async {
    final result =
        await _channel.invokeMethod<Map>('detectLanguage', {'text': text});
    return result?['language'] as String?;
  }

  /// Downloads the model pair if needed (first call for a pair may take a
  /// few seconds), then translates. Throws a [PlatformException] with code
  /// `MODEL_DOWNLOAD_FAILED` or `TRANSLATE_FAILED` on failure.
  static Future<String> translate({
    required String text,
    required String sourceCode,
    required String targetCode,
  }) async {
    final result = await _channel.invokeMethod<Map>('translate', {
      'text': text,
      'source': sourceCode,
      'target': targetCode,
    });
    return (result?['text'] as String?) ?? '';
  }
}
