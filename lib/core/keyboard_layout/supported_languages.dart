/// Languages wired to on-device ML Kit translation in Phase 7 — this is
/// ML Kit Translate's actual full on-device language set (~59 languages,
/// each with its own downloadable model), not a hand-picked subset.
///
/// The master plan asks for "100+ languages"; ML Kit's on-device set
/// tops out around 59, so reaching 100+ needs a cloud provider fallback
/// for languages outside this list. That path isn't live yet — the
/// backend's `translation` router (`backend/app/translation/`) is
/// currently an empty scaffold (all four files are 0 lines), so there's
/// no cloud endpoint to fall back to today. This list is what's
/// actually available right now.
///
/// Punjabi and Malayalam are in the master plan's language list but are
/// **not** available in ML Kit Translate as of this writing — they're
/// left out here rather than silently mapped to a wrong code. (Voice
/// *input* for both still works — see `VoiceLanguages` in Phase 6 — this
/// gap is specifically ML Kit's on-device translate models.)
class SupportedLanguage {
  final String
      code; // matches ML Kit's TranslateLanguage constant name (lowercase)
  final String label;

  const SupportedLanguage(this.code, this.label);
}

class SupportedLanguages {
  SupportedLanguages._();

  static const all = <SupportedLanguage>[
    SupportedLanguage('af', 'Afrikaans'),
    SupportedLanguage('sq', 'Albanian'),
    SupportedLanguage('ar', 'Arabic'),
    SupportedLanguage('be', 'Belarusian'),
    SupportedLanguage('bn', 'Bengali'),
    SupportedLanguage('bg', 'Bulgarian'),
    SupportedLanguage('ca', 'Catalan'),
    SupportedLanguage('zh', 'Chinese'),
    SupportedLanguage('hr', 'Croatian'),
    SupportedLanguage('cs', 'Czech'),
    SupportedLanguage('da', 'Danish'),
    SupportedLanguage('nl', 'Dutch'),
    SupportedLanguage('en', 'English'),
    SupportedLanguage('eo', 'Esperanto'),
    SupportedLanguage('et', 'Estonian'),
    SupportedLanguage('fi', 'Finnish'),
    SupportedLanguage('fr', 'French'),
    SupportedLanguage('gl', 'Galician'),
    SupportedLanguage('ka', 'Georgian'),
    SupportedLanguage('de', 'German'),
    SupportedLanguage('el', 'Greek'),
    SupportedLanguage('gu', 'Gujarati'),
    SupportedLanguage('ht', 'Haitian Creole'),
    SupportedLanguage('he', 'Hebrew'),
    SupportedLanguage('hi', 'Hindi'),
    SupportedLanguage('hu', 'Hungarian'),
    SupportedLanguage('is', 'Icelandic'),
    SupportedLanguage('id', 'Indonesian'),
    SupportedLanguage('ga', 'Irish'),
    SupportedLanguage('it', 'Italian'),
    SupportedLanguage('ja', 'Japanese'),
    SupportedLanguage('kn', 'Kannada'),
    SupportedLanguage('ko', 'Korean'),
    SupportedLanguage('lv', 'Latvian'),
    SupportedLanguage('lt', 'Lithuanian'),
    SupportedLanguage('mk', 'Macedonian'),
    SupportedLanguage('mr', 'Marathi'),
    SupportedLanguage('ms', 'Malay'),
    SupportedLanguage('mt', 'Maltese'),
    SupportedLanguage('mn', 'Mongolian'),
    SupportedLanguage('no', 'Norwegian'),
    SupportedLanguage('fa', 'Persian'),
    SupportedLanguage('pl', 'Polish'),
    SupportedLanguage('pt', 'Portuguese'),
    SupportedLanguage('ro', 'Romanian'),
    SupportedLanguage('ru', 'Russian'),
    SupportedLanguage('sk', 'Slovak'),
    SupportedLanguage('sl', 'Slovenian'),
    SupportedLanguage('es', 'Spanish'),
    SupportedLanguage('sw', 'Swahili'),
    SupportedLanguage('sv', 'Swedish'),
    SupportedLanguage('tl', 'Tagalog'),
    SupportedLanguage('ta', 'Tamil'),
    SupportedLanguage('te', 'Telugu'),
    SupportedLanguage('th', 'Thai'),
    SupportedLanguage('tr', 'Turkish'),
    SupportedLanguage('uk', 'Ukrainian'),
    SupportedLanguage('ur', 'Urdu'),
    SupportedLanguage('vi', 'Vietnamese'),
    SupportedLanguage('cy', 'Welsh'),
  ];

  static SupportedLanguage byCode(String code) =>
      all.firstWhere((l) => l.code == code, orElse: () => all.first);
}
