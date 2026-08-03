import 'package:flutter/services.dart';

/// Dart-side mirror of `VoiceRecognitionChannel.kt`. Only file allowed to
/// reference these raw channel names, matching the [ImeChannel] pattern.
class VoiceChannel {
  VoiceChannel._();

  static const _method = MethodChannel('com.aismartkeyboard.pro/voice');
  static const _events = EventChannel('com.aismartkeyboard.pro/voice_events');

  static Future<void> startListening({required String languageTag}) =>
      _method.invokeMethod('startListening', {'languageTag': languageTag});
  static Future<void> stopListening() => _method.invokeMethod('stopListening');

  /// Events: `listening_started`, `partial_result` ({text}),
  /// `final_result` ({text}), `rms_changed` ({level}), `listening_stopped`,
  /// `error` ({message}), `permission_required`.
  static Stream<Map<String, dynamic>> get events => _events
      .receiveBroadcastStream()
      .map((e) => Map<String, dynamic>.from(e as Map));
}
