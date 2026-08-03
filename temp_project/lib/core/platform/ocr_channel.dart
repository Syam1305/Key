import 'package:flutter/services.dart';

/// Dart-side mirror of `OcrChannel.kt`. Only file allowed to reference the
/// raw channel names, matching [ImeChannel]/[VoiceChannel]/[TranslationChannel].
class OcrChannel {
  OcrChannel._();

  static const _method = MethodChannel('com.aismartkeyboard.pro/ocr');
  static const _events = EventChannel('com.aismartkeyboard.pro/ocr_events');

  static Future<void> captureFromCamera() =>
      _method.invokeMethod('captureFromCamera');
  static Future<void> pickFromGallery() =>
      _method.invokeMethod('pickFromGallery');

  /// Events: `result` ({text}), `error` ({message}), `cancelled`.
  static Stream<Map<String, dynamic>> get events => _events
      .receiveBroadcastStream()
      .map((e) => Map<String, dynamic>.from(e as Map));
}
