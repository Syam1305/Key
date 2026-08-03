import 'package:flutter/services.dart';

class TranslationChannel {
  TranslationChannel._();

  static const _channel = MethodChannel('com.aismartkeyboard.pro/translation');

  static Future<String?> detectLanguage(String text) async {
    final result =
        await _channel.invokeMethod<Map>('detectLanguage', {'text': text});
    return result?['language'] as String?;
  }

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

  static Future<bool> isModelDownloaded({
    required String sourceCode,
    required String targetCode,
  }) async {
    final result = await _channel.invokeMethod<bool>('isModelDownloaded', {
      'source': sourceCode,
      'target': targetCode,
    });
    return result ?? false;
  }
}
