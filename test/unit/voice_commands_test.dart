import 'package:flutter_test/flutter_test.dart';
import 'package:ai_smart_keyboard_pro/presentation/ime_keyboard/voice_commands.dart';

void main() {
  group('VoiceCommands.resolve', () {
    test('empty transcript resolves to noop', () {
      final action = VoiceCommands.resolve('   ');
      expect(action.kind, VoiceActionKind.noop);
    });

    test('"delete that" resolves to deleteLast', () {
      final action = VoiceCommands.resolve('delete that');
      expect(action.kind, VoiceActionKind.deleteLast);
    });

    test('"delete" alone also resolves to deleteLast', () {
      final action = VoiceCommands.resolve('Delete');
      expect(action.kind, VoiceActionKind.deleteLast);
    });

    test('"undo that" resolves to deleteLast', () {
      final action = VoiceCommands.resolve('undo that');
      expect(action.kind, VoiceActionKind.deleteLast);
    });

    test('punctuation commands are case-insensitive', () {
      for (final input in ['period', 'Period', 'PERIOD']) {
        final action = VoiceCommands.resolve(input);
        expect(action.kind, VoiceActionKind.commitText);
        expect(action.text, '.');
      }
    });

    test('"comma" maps to ","', () {
      final action = VoiceCommands.resolve('comma');
      expect(action.text, ',');
    });

    test('"question mark" maps to "?"', () {
      final action = VoiceCommands.resolve('question mark');
      expect(action.text, '?');
    });

    test('"new line" and "newline" both map to a newline character', () {
      expect(VoiceCommands.resolve('new line').text, '\n');
      expect(VoiceCommands.resolve('newline').text, '\n');
    });

    test('ordinary speech is capitalized and committed with a trailing space',
        () {
      final action = VoiceCommands.resolve('hello there');
      expect(action.kind, VoiceActionKind.commitText);
      expect(action.text, 'Hello there ');
    });

    test('already-capitalized speech is not double-capitalized oddly', () {
      final action = VoiceCommands.resolve('Already capitalized');
      expect(action.text, 'Already capitalized ');
    });

    test('leading/trailing whitespace is trimmed before processing', () {
      final action = VoiceCommands.resolve('   hi there   ');
      expect(action.text, 'Hi there ');
    });

    test(
        'a phrase that merely contains a command word is NOT treated as a command',
        () {
      // Guards against over-eager substring matching — "delete" only
      // triggers deleteLast when it IS the whole (trimmed) transcript.
      final action = VoiceCommands.resolve('please delete that email');
      expect(action.kind, VoiceActionKind.commitText);
      expect(action.text, 'Please delete that email ');
    });
  });
}
