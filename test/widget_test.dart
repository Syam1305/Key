import 'package:ai_smart_keyboard_pro/app.dart';
import 'package:ai_smart_keyboard_pro/screens/keyboard_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void _mockPlatformChannels() {
  // Minimal mock for platform channels
}

void main() {
  setUp(_mockPlatformChannels);

  testWidgets('Home screen renders and navigates to keyboard preview',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AiSmartKeyboardApp()));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Keyboard Preview'), findsOneWidget);
    expect(find.text('AI suggestions'), findsOneWidget);
    expect(find.text('Enable microphone access in the AI Smart Keyboard Pro app'), findsNothing);

    await tester.tap(find.text('Keyboard Preview'));
    await tester.pumpAndSettle();

    expect(find.byType(KeyboardPreviewScreen), findsOneWidget);
    expect(find.text('q'), findsOneWidget);
  });

  testWidgets('Toggling AI suggestions switch updates state', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AiSmartKeyboardApp()));
    await tester.pumpAndSettle();

    final switchFinder = find.byType(Switch);
    expect(switchFinder, findsOneWidget);

    final before = tester.widget<Switch>(switchFinder).value;
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    final after = tester.widget<Switch>(switchFinder).value;
    expect(after, isNot(equals(before)));
  });

  testWidgets(
      'Basic QWERTY layout renders in the preview and types into the buffer',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AiSmartKeyboardApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keyboard Preview'));
    await tester.pumpAndSettle();

    expect(find.text('Tap keys below to test typing…'), findsOneWidget);

    await tester.tap(find.text('h'));
    await tester.tap(find.text('i'));
    await tester.pump();

    expect(find.text('hi'), findsOneWidget);
  });
}
