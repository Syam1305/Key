import 'keyboard_layout_data.dart';

/// A keyboard-typing language: a letters grid plus its long-press accent
/// map. **Deliberately not the same type as `SupportedLanguage`** (in
/// `supported_languages.dart`), which is the much longer list of
/// languages ML Kit can *translate* — a language can be translatable
/// without this app having a verified physical key layout for it yet.
///
/// Conflating the two would silently claim a "Hindi keyboard" exists
/// when it doesn't; see the doc comment on `KeyboardLanguages.available`
/// for why the Indic scripts aren't here yet.
class KeyboardLanguage {
  final String code;
  final String label;
  final List<List<KeyboardKey>> letters;
  final Map<String, List<String>> longPressVariants;

  const KeyboardLanguage({
    required this.code,
    required this.label,
    required this.letters,
    required this.longPressVariants,
  });
}

class KeyboardLanguages {
  KeyboardLanguages._();

  static const enUS = KeyboardLanguage(
    code: 'en-US',
    label: 'English (US)',
    letters: KeyboardLayoutData.basicQwerty,
    longPressVariants: KeyboardLayoutData.enUsLongPress,
  );

  static const esES = KeyboardLanguage(
    code: 'es-ES',
    label: 'Español',
    letters: KeyboardLayoutData.spanishQwerty,
    longPressVariants: KeyboardLayoutData.esLongPress,
  );

  /// Languages the Globe key actually cycles through.
  ///
  /// The master plan's voice-typing language list (Telugu, Hindi, Tamil,
  /// Kannada, Malayalam, Marathi, Gujarati, Punjabi, Urdu — see
  /// `voice_commands.dart` / the voice module) is intentionally **not**
  /// duplicated here. Those are speech-to-text languages; a *typed*
  /// Devanagari/Tamil/Telugu/etc. layout (InScript or otherwise) is a
  /// precise, standardized character-to-key mapping that needs to be
  /// sourced from an authoritative reference (Unicode CLDR keyboard
  /// data, or AOSP LatinIME's own layout XML) rather than hand-typed
  /// from memory — a transposed key in a script layout is a much worse
  /// failure mode than a missing feature. Wiring those in is a follow-up
  /// once that reference data is pulled in; the switching mechanism
  /// itself (this list, `KeyboardController._cycleKeyboardLanguage`,
  /// and the Globe key) is what's being delivered now, proven with a
  /// second real layout (Spanish) end-to-end.
  static const available = [enUS, esES];
}
