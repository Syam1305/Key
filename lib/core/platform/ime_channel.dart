import 'package:flutter/services.dart';

/// Dart-side mirror of the Kotlin channel contract defined in Phase 1
/// (`android_ime_architecture.md`). This is the *only* file allowed to
/// reference these raw channel names — everything else in `keyboard_ui`
/// calls through [ImeChannel], never `MethodChannel`/`EventChannel`
/// directly, so the platform contract has one source of truth on the Dart
/// side too (mirrors `KeyboardSettingsLocalDataSource` being the only file
/// touching `shared_preferences` in Phase 3).
class ImeChannel {
  ImeChannel._();

  static const _input = MethodChannel('com.aismartkeyboard.pro/input');
  static const _state = EventChannel('com.aismartkeyboard.pro/state');

  static Future<void> commitText(String text) =>
      _input.invokeMethod('commitText', {'text': text});

  static Future<void> deleteSurroundingText({int before = 1, int after = 0}) =>
      _input.invokeMethod(
          'deleteSurroundingText', {'before': before, 'after': after});

  static Future<void> setComposingText(String text) =>
      _input.invokeMethod('setComposingText', {'text': text});

  static Future<void> finishComposingText() =>
      _input.invokeMethod('finishComposingText');

  static Future<void> sendEnter() => _input.invokeMethod('sendEnter');

  static Future<String> getTextBeforeCursor({
    int maxLength = 300,
  }) async {
    final result = await _input.invokeMethod<String>(
      'getTextBeforeCursor',
      {
        'maxLength': maxLength,
      },
    );

    return result ?? '';
  }

  static Future<String> getTextAfterCursor({int maxLength = 300}) async {
    final result = await _input.invokeMethod<String>(
      'getTextAfterCursor',
      {'maxLength': maxLength},
    );
    return result ?? '';
  }

  static Future<void> deleteAll() => _input.invokeMethod('deleteAll');

  /// Emits a map per event, e.g.
  /// `{event: "keyboard_shown", inputType: 1, imeAction: 0, hostPackage: "com.whatsapp"}`
  /// or `{event: "keyboard_hidden"}`.
  static Stream<Map<String, dynamic>> get stateEvents => _state
      .receiveBroadcastStream()
      .map((e) => Map<String, dynamic>.from(e as Map));
}
