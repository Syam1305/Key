/// Languages wired to on-device ML Kit translation in Phase 7. This is a
/// subset of ML Kit's ~59 supported languages, matching the master plan's
/// language list where ML Kit actually supports the language on-device.
///
/// Punjabi and Malayalam are in the master plan's language list but are
/// **not** available in ML Kit Translate as of this writing — they're
/// left out here rather than silently mapped to a wrong code, and are
/// flagged to move to the cloud provider (Gemini/Claude/OpenAI) once
/// Phase 10's backend exists.
class SupportedLanguage {
  final String
      code; // matches ML Kit's TranslateLanguage constant name (lowercase)
  final String label;

  const SupportedLanguage(this.code, this.label);
}

class SupportedLanguages {
  SupportedLanguages._();

  static const all = <SupportedLanguage>[
    SupportedLanguage('en', 'English'),
    SupportedLanguage('hi', 'Hindi'),
    SupportedLanguage('te', 'Telugu'),
    SupportedLanguage('ta', 'Tamil'),
    SupportedLanguage('kn', 'Kannada'),
    SupportedLanguage('mr', 'Marathi'),
    SupportedLanguage('gu', 'Gujarati'),
    SupportedLanguage('ur', 'Urdu'),
    SupportedLanguage('bn', 'Bengali'),
    SupportedLanguage('es', 'Spanish'),
    SupportedLanguage('fr', 'French'),
    SupportedLanguage('de', 'German'),
  ];

  static SupportedLanguage byCode(String code) =>
      all.firstWhere((l) => l.code == code, orElse: () => all.first);
}
