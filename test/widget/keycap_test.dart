import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_smart_keyboard_pro/core/keyboard_layout/keyboard_layout_data.dart';
import 'package:ai_smart_keyboard_pro/core/theme/app_theme.dart';
import 'package:ai_smart_keyboard_pro/core/widgets/keycap.dart';
import 'package:ai_smart_keyboard_pro/domain/entities/key_type.dart';

/// Tests the Keycap widget in isolation, wrapped only in the app theme
/// (not the full app) — this is what makes it a widget test rather than
/// the broader integration-style tests in test/widget_test.dart.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(body: Row(children: [child])),
  );
}

void main() {
  testWidgets('renders its label and responds to tap', (tester) async {
    var tapped = false;
    const key = KeyboardKey('a');

    await tester.pumpWidget(
      _wrap(Keycap(keyData: key, onTap: () => tapped = true)),
    );

    expect(find.text('a'), findsOneWidget);

    await tester.tap(find.text('a'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('displayLabelOverride takes priority over keyData.label',
      (tester) async {
    const key = KeyboardKey('a');

    await tester.pumpWidget(
      _wrap(const Keycap(keyData: key, displayLabelOverride: 'A')),
    );

    expect(find.text('A'), findsOneWidget);
    expect(find.text('a'), findsNothing);
  });

  testWidgets(
      'the Enter key renders (gradient fill, not asserting exact colors)',
      (tester) async {
    const key = KeyboardKey('⏎', type: KeyType.enter, flex: 2);

    await tester.pumpWidget(_wrap(const Keycap(keyData: key)));

    expect(find.text('⏎'), findsOneWidget);
    final container =
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.gradient, isNotNull);
  });

  testWidgets('a non-enter key has a flat fill, not a gradient',
      (tester) async {
    const key = KeyboardKey('a');

    await tester.pumpWidget(_wrap(const Keycap(keyData: key)));

    final container =
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.gradient, isNull);
    expect(decoration.color, isNotNull);
  });
}
