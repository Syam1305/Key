import 'package:flutter_test/flutter_test.dart';
import 'package:ai_smart_keyboard_pro/core/keyboard_layout/word_dictionary.dart';

void main() {
  group('WordDictionary.suggestionsFor', () {
    test('empty prefix returns no suggestions', () {
      expect(WordDictionary.suggestionsFor(''), isEmpty);
    });

    test('returns only words that start with the given prefix', () {
      final results = WordDictionary.suggestionsFor('hel');
      expect(results, isNotEmpty);
      for (final word in results) {
        expect(word.toLowerCase().startsWith('hel'), isTrue);
      }
    });

    test('matching is case-insensitive', () {
      final lower = WordDictionary.suggestionsFor('the');
      final upper = WordDictionary.suggestionsFor('THE');
      expect(upper, lower);
    });

    test('excludes the exact match itself, not just prefix duplicates', () {
      // "the" is in the dictionary; querying "the" should not return
      // "the" as a suggestion for completing what's already fully typed.
      final results = WordDictionary.suggestionsFor('the');
      expect(results, isNot(contains('the')));
    });

    test('respects the limit parameter', () {
      final results = WordDictionary.suggestionsFor('t', limit: 2);
      expect(results.length, lessThanOrEqualTo(2));
    });

    test('default limit is 3', () {
      final results = WordDictionary.suggestionsFor('t');
      expect(results.length, lessThanOrEqualTo(3));
    });

    test('a prefix matching nothing returns an empty list', () {
      final results = WordDictionary.suggestionsFor('zzzqqq');
      expect(results, isEmpty);
    });
  });
}
