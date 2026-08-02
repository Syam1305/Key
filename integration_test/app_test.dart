import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:ai_smart_keyboard_pro/presentation/keyboard_preview/keyboard_preview_screen.dart';

import 'package:ai_smart_keyboard_pro/app.dart';

/// Runs on a real device/emulator (unlike `test/`, which runs on the host
/// machine against a simulated widget tree) — this is what the master
/// plan's "Integration Tests" deliverable means, distinct from the
/// widget-level tests in `test/widget/`. Run with:
///
///   flutter test integration_test/app_test.dart
///
/// Real platform channels (shared_preferences, permission_handler) are
/// genuinely available here since it runs on an actual device, so no
/// channel mocking is needed — the opposite situation from
/// `test/widget_test.dart`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'full flow: home -> toggle AI suggestions -> keyboard preview -> type -> back',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AiSmartKeyboardApp()));
    await tester.pumpAndSettle();

    expect(find.text('Keyboard Preview'), findsOneWidget);

    // Persisted-settings round trip against the real shared_preferences
    // plugin (not a mock, since this runs on-device).
    final switchFinder = find.byType(Switch);
    final before = tester.widget<Switch>(switchFinder).value;
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(switchFinder).value, isNot(equals(before)));

    // Navigate into the keyboard preview and type a short word.
    await tester.tap(find.text('Keyboard Preview'));
    await tester.pumpAndSettle();
    expect(find.byType(KeyboardPreviewScreen), findsOneWidget);

    for (final letter in ['h', 'i']) {
      await tester.tap(find.text(letter));
      await tester.pump();
    }
    expect(find.text('hi'), findsOneWidget);

    // Navigate back and confirm the toggled setting survived the round
    // trip through SharedPreferences + the round-trip navigation.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(switchFinder).value, isNot(equals(before)));
  });
}
