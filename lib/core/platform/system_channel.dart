import 'package:flutter/services.dart';

class SystemChannel {
  SystemChannel._();

  static const _channel = MethodChannel('com.aismartkeyboard.pro/system');

  static Future<void> speak(String text) =>
      _channel.invokeMethod('speak', {'text': text});

  static Future<void> stopSpeaking() => _channel.invokeMethod('stopSpeaking');

  static Future<void> shareText(String text) =>
      _channel.invokeMethod('shareText', {'text': text});
}
