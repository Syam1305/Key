import 'package:flutter/services.dart';

enum OcrScript { latin, devanagari }

class OcrScripts {
  OcrScripts._();

  static const _tags = {
    OcrScript.latin: 'latin',
    OcrScript.devanagari: 'devanagari',
  };

  static const _labels = {
    OcrScript.latin: 'Latin (English, etc.)',
    OcrScript.devanagari: 'Devanagari (Hindi/Marathi)',
  };

  static String tagOf(OcrScript script) => _tags[script]!;
  static String labelOf(OcrScript script) => _labels[script]!;

  static const available = [OcrScript.latin, OcrScript.devanagari];
}

class OcrChannel {
  OcrChannel._();

  static const _method = MethodChannel('com.aismartkeyboard.pro/ocr');
  static const _events = EventChannel('com.aismartkeyboard.pro/ocr_events');

  static Future<void> captureFromCamera({OcrScript script = OcrScript.latin}) =>
      _method.invokeMethod('captureFromCamera', {
        'script': OcrScripts.tagOf(script),
      });

  static Future<void> pickFromGallery({OcrScript script = OcrScript.latin}) =>
      _method.invokeMethod('pickFromGallery', {
        'script': OcrScripts.tagOf(script),
      });

  static Stream<Map<String, dynamic>> get events => _events
      .receiveBroadcastStream()
      .map((e) => Map<String, dynamic>.from(e as Map));
}
