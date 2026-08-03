/// Basic voice command parsing for Phase 6's "Voice Commands" deliverable.
/// Deliberately small and literal (exact-phrase matching) rather than NLU —
/// Phase 9 (AI Module) is where fuzzier command understanding could live
/// if needed; this proves the plumbing (recognize -> route -> act) works.
enum VoiceActionKind { commitText, deleteLast, clearAll, noop }

class VoiceAction {
  final VoiceActionKind kind;
  final String? text;
  const VoiceAction._(this.kind, this.text);

  static VoiceAction commit(String text) =>
      VoiceAction._(VoiceActionKind.commitText, text);
  static const deleteLast = VoiceAction._(VoiceActionKind.deleteLast, null);
  static const clearAll = VoiceAction._(VoiceActionKind.clearAll, null);
  static const noop = VoiceAction._(VoiceActionKind.noop, null);
}

class VoiceCommands {
  VoiceCommands._();

  static const Map<String, String> _punctuationCommands = {
    'period': '.',
    'full stop': '.',
    'comma': ',',
    'question mark': '?',
    'exclamation mark': '!',
    'exclamation point': '!',
    'new line': '\n',
    'newline': '\n',
  };

  static const Set<String> _deleteCommands = {
    'delete that',
    'delete',
    'undo that',
  };

  static const Set<String> _clearAllCommands = {
    'clear all',
    'clear all text',
    'delete all',
    'delete everything',
    'erase everything',
  };

  static VoiceAction resolve(String rawTranscript) {
    final trimmed = rawTranscript.trim();
    if (trimmed.isEmpty) return VoiceAction.noop;

    final lower = trimmed.toLowerCase();

    if (_clearAllCommands.contains(lower)) {
      return VoiceAction.clearAll;
    }

    if (_deleteCommands.contains(lower)) {
      return VoiceAction.deleteLast;
    }

    final punctuation = _punctuationCommands[lower];
    if (punctuation != null) {
      return VoiceAction.commit(punctuation);
    }

    final capitalized = trimmed[0].toUpperCase() + trimmed.substring(1);
    return VoiceAction.commit('$capitalized ');
  }
}
