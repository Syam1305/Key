/// Pure, stateless helpers for typing-assist behavior (auto-capitalization,
/// double-space-to-period). Kept separate from [KeyboardController] so this
/// logic is unit-testable without a widget/platform-channel harness — the
/// controller owns *when* to call these, this class owns the *rule*.
class TextInputHelper {
  TextInputHelper._();

  static const _sentenceEnders = {'.', '!', '?'};

  /// Whether the character that ends a just-committed chunk of text should
  /// cause the *next* typed letter to be auto-capitalized. `null`/empty
  /// input means "start of field", which always capitalizes.
  static bool isSentenceEnd(String? lastCommittedChar) {
    if (lastCommittedChar == null || lastCommittedChar.isEmpty) return true;
    return _sentenceEnders.contains(lastCommittedChar);
  }

  /// Double-space-to-period: true when the user just typed a second space
  /// immediately after a first one with no other input in between.
  static bool isDoubleSpace({required bool lastCommittedWasSpace}) =>
      lastCommittedWasSpace;
}
