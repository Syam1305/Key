/// Simple built-in dictionary used for keyboard suggestions.
///
/// This is a lightweight frequency-based dictionary.
/// Future phases can replace it with a larger language model.
class WordDictionary {
  WordDictionary._();

  static const List<String> _commonWords = [
    'I',
    'you',
    'we',
    'they',
    'he',
    'she',
    'it',
    'hello',
    'hi',
    'good',
    'morning',
    'afternoon',
    'evening',
    'night',
    'yes',
    'no',
    'please',
    'thanks',
    'thank',
    'welcome',
    'how',
    'what',
    'when',
    'where',
    'why',
    'who',
    'today',
    'tomorrow',
    'yesterday',
    'home',
    'office',
    'school',
    'college',
    'friend',
    'family',
    'love',
    'work',
    'meeting',
    'call',
    'message',
    'phone',
    'keyboard',
    'translate',
    'translation',
    'voice',
    'camera',
    'photo',
    'image',
    'text',
    'copy',
    'paste',
    'share',
    'save',
    'send',
    'open',
    'close',
    'settings',
    'language',
    'english',
    'telugu',
    'hindi',
  ];

  /// Returns up to [limit] suggestions whose prefix matches [prefix].
  static List<String> suggestionsFor(
    String prefix, {
    int limit = 3,
  }) {
    if (prefix.isEmpty) {
      return const [];
    }

    final lower = prefix.toLowerCase();

    return _commonWords
        .where(
          (word) =>
              word.toLowerCase().startsWith(lower) &&
              word.toLowerCase() != lower,
        )
        .take(limit)
        .toList();
  }

  static const List<String> _sentenceStarters = [
    'I',
    'The',
    'We',
    'Please',
    'Thanks',
  ];

  static List<String> nextWordSuggestions({
    bool afterSentenceEnd = false,
    int limit = 3,
  }) {
    final source = afterSentenceEnd ? _sentenceStarters : _commonWords;

    return source.take(limit).toList();
  }
}
