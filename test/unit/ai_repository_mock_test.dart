import 'package:flutter_test/flutter_test.dart';
import 'package:ai_smart_keyboard_pro/core/utils/result.dart';
import 'package:ai_smart_keyboard_pro/data/repositories/ai_repository_mock_impl.dart';
import 'package:ai_smart_keyboard_pro/domain/entities/ai_tone.dart';

void main() {
  late AIRepositoryMockImpl repo;

  setUp(() {
    repo = AIRepositoryMockImpl();
  });

  group('rewrite', () {
    test('professional tone prepends a framing phrase', () async {
      final result =
          await repo.rewrite('lets meet tomorrow', AITone.professional);
      final text = (result as Success<String>).value;
      expect(text, 'I would like to note that Lets meet tomorrow');
    });

    test('friendly tone appends an emoji', () async {
      final result = await repo.rewrite('see you soon', AITone.friendly);
      final text = (result as Success<String>).value;
      expect(text, 'See you soon 😊');
    });

    test('improve tone ensures the text ends with a period', () async {
      final result = await repo.rewrite('this needs polish', AITone.improve);
      final text = (result as Success<String>).value;
      expect(text, 'This needs polish.');
    });

    test('improve tone does not double up an existing period', () async {
      final result = await repo.rewrite('already punctuated.', AITone.improve);
      final text = (result as Success<String>).value;
      expect(text, 'Already punctuated.');
    });

    test(
        'shorten tone caps output at 8 words and adds an ellipsis if truncated',
        () async {
      final longText = List.generate(12, (i) => 'word$i').join(' ');
      final result = await repo.rewrite(longText, AITone.shorten);
      final text = (result as Success<String>).value;
      expect(text.endsWith('…'), isTrue);
      // 8 words + the ellipsis suffix, capitalization on the first word only.
      final wordCount = text.replaceAll('…', '').trim().split(' ').length;
      expect(wordCount, 8);
    });

    test('empty input returns a Failure, not a Success', () async {
      final result = await repo.rewrite('   ', AITone.professional);
      expect(result, isA<Failure<String>>());
    });
  });

  group('fixGrammar', () {
    test('capitalizes the first letter and adds a trailing period', () async {
      final result = await repo.fixGrammar('this is a test');
      final text = (result as Success<String>).value;
      expect(text, 'This is a test.');
    });

    test('does not add a period if the text already ends with ? or !',
        () async {
      final question =
          (await repo.fixGrammar('is this correct?') as Success<String>).value;
      expect(question, 'Is this correct?');

      final exclamation =
          (await repo.fixGrammar('watch out!') as Success<String>).value;
      expect(exclamation, 'Watch out!');
    });

    test('empty input returns a Failure', () async {
      final result = await repo.fixGrammar('');
      expect(result, isA<Failure<String>>());
    });
  });

  group('summarize', () {
    test('text at or under 12 words is returned unchanged (trimmed)', () async {
      final result = await repo.summarize('  a short sentence to summarize  ');
      final text = (result as Success<String>).value;
      expect(text, 'a short sentence to summarize');
    });

    test('text over 12 words is truncated to 12 words plus an ellipsis',
        () async {
      final longText = List.generate(20, (i) => 'w$i').join(' ');
      final result = await repo.summarize(longText);
      final text = (result as Success<String>).value;
      expect(text.endsWith('…'), isTrue);
      expect(text.replaceAll('…', '').trim().split(' ').length, 12);
    });
  });

  group('continueWriting', () {
    test('appends a canned continuation to the original text', () async {
      final result = await repo.continueWriting('Dear team,');
      final text = (result as Success<String>).value;
      expect(text.startsWith('Dear team,'), isTrue);
      expect(text.contains('worth following up on soon'), isTrue);
    });
  });

  group('smartReplies', () {
    test('returns exactly 3 canned replies for non-empty input', () async {
      final result = await repo.smartReplies('are we still on for lunch?');
      final replies = (result as Success<List<String>>).value;
      expect(replies.length, 3);
    });

    test('empty input returns a Failure', () async {
      final result = await repo.smartReplies('');
      expect(result, isA<Failure<List<String>>>());
    });
  });
}
