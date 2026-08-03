import '../../domain/entities/key_type.dart';

/// Data model for a keyboard layout. `basicQwerty` is rendered uppercase
/// or lowercase dynamically at the widget layer based on shift state (see
/// `KeyboardController.shiftState`) rather than storing two separate
/// letter grids — only the symbols layer needs its own grid, since it has
/// entirely different keys, not just a case change.

class KeyboardKey {
  final String label;
  final KeyType type;
  final int flex;

  const KeyboardKey(this.label, {this.type = KeyType.character, this.flex = 1});
}

class KeyboardLayoutData {
  KeyboardLayoutData._();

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

  static const List<List<KeyboardKey>> symbols = [
    [
      KeyboardKey('1'),
      KeyboardKey('2'),
      KeyboardKey('3'),
      KeyboardKey('4'),
      KeyboardKey('5'),
      KeyboardKey('6'),
      KeyboardKey('7'),
      KeyboardKey('8'),
      KeyboardKey('9'),
      KeyboardKey('0'),
    ],
    [
      KeyboardKey('@'),
      KeyboardKey('#'),
      KeyboardKey(r'$'),
      KeyboardKey('_'),
      KeyboardKey('&'),
      KeyboardKey('-'),
      KeyboardKey('+'),
      KeyboardKey('('),
      KeyboardKey(')'),
      KeyboardKey('/'),
    ],
    [
      KeyboardKey('=\\<', type: KeyType.shift, flex: 2),
      KeyboardKey('*'),
      KeyboardKey('"'),
      KeyboardKey("'"),
      KeyboardKey(':'),
      KeyboardKey(';'),
      KeyboardKey('!'),
      KeyboardKey('?'),
      KeyboardKey('⌫', type: KeyType.backspace, flex: 2),
    ],
    [
      KeyboardKey('ABC', type: KeyType.letters, flex: 2),
      KeyboardKey('🌐', type: KeyType.globe, flex: 1),
      KeyboardKey(',', flex: 1),
      KeyboardKey('space', type: KeyType.space, flex: 4),
      KeyboardKey('.', flex: 1),
      KeyboardKey('⏎', type: KeyType.enter, flex: 2),
    ],
  ];
}
