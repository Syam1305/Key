/// Long-press accent/variant popups, keyed by the *lowercase* base
  /// character. Standard iOS/Android accent sets — deliberately only the
  /// common Latin diacritics here; this map belongs to the English (US)
  /// layout specifically (see `KeyboardLanguages.enUS`), not every
  /// language, since e.g. Spanish's own map differs slightly.
  static const Map<String, List<String>> enUsLongPress = {
    'a': ['á', 'à', 'â', 'ä', 'ã', 'å'],
    'e': ['é', 'è', 'ê', 'ë'],
    'i': ['í', 'ì', 'î', 'ï'],
    'o': ['ó', 'ò', 'ô', 'ö', 'õ'],
    'u': ['ú', 'ù', 'û', 'ü'],
    's': ['ß', 'ś'],
    'c': ['ç'],
    'n': ['ñ'],
    'y': ['ý'],
    '.': ['…'],
    '?': ['¿'],
    '!': ['¡'],
  };

  /// Spanish (España) QWERTY — identical to the English layout except for
  /// the dedicated `ñ` key at the end of the home row, which is the one
  /// physical difference on a real es-ES keyboard (everything else,
  /// including where accents live, is handled via long-press, same as a
  /// phone keyboard rather than a hardware keyboard).
  static const List<List<KeyboardKey>> spanishQwerty = [
    [
      KeyboardKey('q'),
      KeyboardKey('w'),
      KeyboardKey('e'),
      KeyboardKey('r'),
      KeyboardKey('t'),
      KeyboardKey('y'),
      KeyboardKey('u'),
      KeyboardKey('i'),
      KeyboardKey('o'),
      KeyboardKey('p'),
    ],
    [
      KeyboardKey('a'),
      KeyboardKey('s'),
      KeyboardKey('d'),
      KeyboardKey('f'),
      KeyboardKey('g'),
      KeyboardKey('h'),
      KeyboardKey('j'),
      KeyboardKey('k'),
      KeyboardKey('l'),
      KeyboardKey('ñ'),
    ],
    [
      KeyboardKey('⇧', type: KeyType.shift, flex: 2),
      KeyboardKey('z'),
      KeyboardKey('x'),
      KeyboardKey('c'),
      KeyboardKey('v'),
      KeyboardKey('b'),
      KeyboardKey('n'),
      KeyboardKey('m'),
      KeyboardKey('⌫', type: KeyType.backspace, flex: 2),
    ],
    [
      KeyboardKey('?123', type: KeyType.symbols, flex: 2),
      KeyboardKey('🌐', type: KeyType.globe, flex: 1),
      KeyboardKey(',', flex: 1),
      KeyboardKey('space', type: KeyType.space, flex: 4),
      KeyboardKey('.', flex: 1),
      KeyboardKey('⏎', type: KeyType.enter, flex: 2),
    ],
  ];

  static const Map<String, List<String>> esLongPress = {
    'a': ['á'],
    'e': ['é'],
    'i': ['í'],
    'o': ['ó'],
    'u': ['ú', 'ü'],
    '!': ['¡'],
    '?': ['¿'],
  };
}