/// A speech-recognition language: Android's `SpeechRecognizer` accepts a
/// BCP-47 locale tag via `RecognizerIntent.EXTRA_LANGUAGE` and the
/// on-device/Google app recognizer resolves it — unlike a typed keyboard
/// layout, there's no bespoke key-to-glyph mapping to get wrong here,
/// just picking the correct standard locale tag per language, so all ten
/// languages from the master plan's "Voice Typing" section are included.
///
/// [code] matches `SupportedLanguage.code` (`supported_languages.dart`)
/// where a translation target also exists, so voice input can be piped
/// into `TranslationChannel` directly — see
/// `KeyboardController.translateVoiceInput`.
class VoiceLanguage {
  final String code;
  final String tag;
  final String label;

  const VoiceLanguage(this.code, this.tag, this.label);
}

class VoiceLanguages {
  VoiceLanguages._();

  static const enUS = VoiceLanguage('en', 'en-US', 'English');
  static const hiIN = VoiceLanguage('hi', 'hi-IN', 'Hindi');
  static const teIN = VoiceLanguage('te', 'te-IN', 'Telugu');
  static const taIN = VoiceLanguage('ta', 'ta-IN', 'Tamil');
  static const knIN = VoiceLanguage('kn', 'kn-IN', 'Kannada');
  static const mlIN = VoiceLanguage('ml', 'ml-IN', 'Malayalam');
  static const mrIN = VoiceLanguage('mr', 'mr-IN', 'Marathi');
  static const guIN = VoiceLanguage('gu', 'gu-IN', 'Gujarati');
  static const paIN = VoiceLanguage('pa', 'pa-IN', 'Punjabi');
  static const urIN = VoiceLanguage('ur', 'ur-IN', 'Urdu');

  static const all = [
    enUS,
    hiIN,
    teIN,
    taIN,
    knIN,
    mlIN,
    mrIN,
    guIN,
    paIN,
    urIN,
  ];
}
