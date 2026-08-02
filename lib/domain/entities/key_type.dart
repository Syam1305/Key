/// What a keyboard key *does* when tapped. Lives in `domain/entities/`
/// (not `core/keyboard_layout/`, where it originally lived) because it's
/// a pure concept the domain layer reasons about — `KeyboardController`
/// switches on it to decide what to send over `ImeChannel` — not
/// presentation- or data-layer specific. `core/keyboard_layout/keyboard_layout_data.dart`
/// re-exports this so existing imports of that file keep working
/// unchanged.
enum KeyType {
  character,
  shift,
  backspace,
  space,
  enter,
  symbols,
  letters,
  globe
}
