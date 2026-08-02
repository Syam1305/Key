/// Minimal data model for a keyboard layout. Phase 2 ships a hardcoded
/// basic QWERTY layout so the preview screen has something real to render;
/// Phase 5 (Keyboard UI) replaces this with per-language layouts loaded
/// from `core_shared` and driven by the IME's active subtype.
enum KeyType { character, shift, backspace, space, enter, symbols }

class KeyboardKey {
  final String label;
  final KeyType type;
  final int flex; // relative width within its row

  const KeyboardKey(this.label, {this.type = KeyType.character, this.flex = 1});
}

class KeyboardLayoutData {
  KeyboardLayoutData._();

  static const List<List<KeyboardKey>> basicQwerty = [
    [
      KeyboardKey('q'), KeyboardKey('w'), KeyboardKey('e'), KeyboardKey('r'),
      KeyboardKey('t'), KeyboardKey('y'), KeyboardKey('u'), KeyboardKey('i'),
      KeyboardKey('o'), KeyboardKey('p'),
    ],
    [
      KeyboardKey('a'), KeyboardKey('s'), KeyboardKey('d'), KeyboardKey('f'),
      KeyboardKey('g'), KeyboardKey('h'), KeyboardKey('j'), KeyboardKey('k'),
      KeyboardKey('l'),
    ],
    [
      KeyboardKey('⇧', type: KeyType.shift, flex: 2),
      KeyboardKey('z'), KeyboardKey('x'), KeyboardKey('c'), KeyboardKey('v'),
      KeyboardKey('b'), KeyboardKey('n'), KeyboardKey('m'),
      KeyboardKey('⌫', type: KeyType.backspace, flex: 2),
    ],
    [
      KeyboardKey('?123', type: KeyType.symbols, flex: 2),
      KeyboardKey(',', flex: 1),
      KeyboardKey('space', type: KeyType.space, flex: 5),
      KeyboardKey('.', flex: 1),
      KeyboardKey('⏎', type: KeyType.enter, flex: 2),
    ],
  ];
}
