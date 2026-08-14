import 'key_type.dart';

/// A single key on the keyboard grid.
class KeyboardKey {
  final String label;
  final KeyType type;
  final int flex;

  const KeyboardKey(
    this.label, {
    this.type = KeyType.character,
    this.flex = 1,
  });
}
