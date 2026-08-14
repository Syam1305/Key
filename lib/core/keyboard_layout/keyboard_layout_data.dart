/// Keyboard layout definitions for AI Smart Keyboard Pro.
///
/// This file is the single source of truth for the keyboard key model,
/// key types, basic QWERTY layouts, and long-press accent variants.
library;

export '../../domain/entities/key_type.dart';
export '../../domain/entities/keyboard_key.dart';

import '../../domain/entities/key_type.dart';
import '../../domain/entities/keyboard_key.dart';

class KeyboardLayoutData {
  KeyboardLayoutData._();

  /// Basic English QWERTY layout.
  static const List<List<KeyboardKey>> basicQwerty = [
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
    ],
    [
      KeyboardKey(
        '⇧',
        type: KeyType.shift,
        flex: 2,
      ),
      KeyboardKey('z'),
      KeyboardKey('x'),
      KeyboardKey('c'),
      KeyboardKey('v'),
      KeyboardKey('b'),
      KeyboardKey('n'),
      KeyboardKey('m'),
      KeyboardKey(
        '⌫',
        type: KeyType.backspace,
        flex: 2,
      ),
    ],
    [
      KeyboardKey(
        '?123',
        type: KeyType.symbols,
        flex: 2,
      ),
      KeyboardKey(
        '🌐',
        type: KeyType.globe,
        flex: 1,
      ),
      KeyboardKey(
        ',',
        flex: 1,
      ),
      KeyboardKey(
        'space',
        type: KeyType.space,
        flex: 4,
      ),
      KeyboardKey(
        '.',
        flex: 1,
      ),
      KeyboardKey(
        '⏎',
        type: KeyType.enter,
        flex: 2,
      ),
    ],
  ];

  /// English/US long-press accent and variant characters.
  ///
  /// Keys are stored using their lowercase base character.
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

  /// Spanish (Spain) QWERTY layout.
  ///
  /// The dedicated ñ key is included on the home row.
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
      KeyboardKey(
        '⇧',
        type: KeyType.shift,
        flex: 2,
      ),
      KeyboardKey('z'),
      KeyboardKey('x'),
      KeyboardKey('c'),
      KeyboardKey('v'),
      KeyboardKey('b'),
      KeyboardKey('n'),
      KeyboardKey('m'),
      KeyboardKey(
        '⌫',
        type: KeyType.backspace,
        flex: 2,
      ),
    ],
    [
      KeyboardKey(
        '?123',
        type: KeyType.symbols,
        flex: 2,
      ),
      KeyboardKey(
        '🌐',
        type: KeyType.globe,
        flex: 1,
      ),
      KeyboardKey(
        ',',
        flex: 1,
      ),
      KeyboardKey(
        'space',
        type: KeyType.space,
        flex: 4,
      ),
      KeyboardKey(
        '.',
        flex: 1,
      ),
      KeyboardKey(
        '⏎',
        type: KeyType.enter,
        flex: 2,
      ),
    ],
  ];

  /// Spanish long-press accent and punctuation variants.
  static const Map<String, List<String>> esLongPress = {
    'a': ['á'],
    'e': ['é'],
    'i': ['í'],
    'o': ['ó'],
    'u': ['ú', 'ü'],
    '!': ['¡'],
    '?': ['¿'],
  };

  /// Basic symbols layout.
  static const List<List<KeyboardKey>> symbols = [
    [
      KeyboardKey('1'), KeyboardKey('2'), KeyboardKey('3'), KeyboardKey('4'),
      KeyboardKey('5'), KeyboardKey('6'), KeyboardKey('7'), KeyboardKey('8'),
      KeyboardKey('9'), KeyboardKey('0'),
    ],
    [
      KeyboardKey('@'), KeyboardKey('#'), KeyboardKey('\$'), KeyboardKey('_'),
      KeyboardKey('&'), KeyboardKey('-'), KeyboardKey('+'), KeyboardKey('('),
      KeyboardKey(')'), KeyboardKey('/'),
    ],
    [
      KeyboardKey('*', flex: 2), KeyboardKey('"'), KeyboardKey('\''),
      KeyboardKey(':'), KeyboardKey(';'), KeyboardKey('!'), KeyboardKey('?'),
      KeyboardKey('⌫', type: KeyType.backspace, flex: 2),
    ],
    [
      KeyboardKey('ABC', type: KeyType.letters, flex: 2),
      KeyboardKey(',', flex: 1),
      KeyboardKey('space', type: KeyType.space, flex: 5),
      KeyboardKey('.', flex: 1),
      KeyboardKey('⏎', type: KeyType.enter, flex: 2),
    ],
  ];
}
