import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_smart_keyboard_pro/presentation/keyboard_preview/keyboard_preview_screen.dart';

import 'package:ai_smart_keyboard_pro/app.dart';

/// Real device/plugin channels never exist in the widget-test environment
/// — without mocking them, `SharedPreferences.getInstance()` (used by
/// `KeyboardSettingsController`) and `permission_handler` (used by the
/// home screen's mic permission card) throw `MissingPluginException`
/// inside async calls the test never directly awaits, which
/// `flutter test` reports as a failure. `SharedPreferences.setMockInitialValues`
/// is the package's own documented test API; the permission_handler mock
/// pins to its current method-channel name/shape (see the package's
/// `PermissionHandlerAndroid`/`MethodChannelPermissionHandler`) — if a
/// future permission_handler major version changes that wire format,
/// update this mock accordingly.
void _mockPlatformChannels() {
  SharedPreferences.setMockInitialValues({});

  const permissionChannel =
      MethodChannel('flutter.baseflow.com/permissions/methods');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    permissionChannel,
    (call) async {
      switch (call.method) {
        case 'checkPermissionStatus':
          return 0; // PermissionStatus.denied
        case 'requestPermissions':
          // The real plugin returns a Map<permissionCode, statusCode> keyed
          // by each requested permission. None of the tests in this file
          // exercise the "Enable" button (only `checkPermissionStatus` via
          // `MicPermission.isGranted()` in initState runs), so this exact
          // shape is untested here — verify against the installed
          // permission_handler version if a future test taps "Enable".
          final permissions = (call.arguments as List).cast<int>();
          return {for (final p in permissions) p: 0};
        default:
          return null;
      }
    },
  );
}

void main() {
  setUp(_mockPlatformChannels);

  testWidgets('Home screen renders and navigates to keyboard preview',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AiSmartKeyboardApp()));
    await tester.pumpAndSettle();

    expect(find.text('Keyboard Preview'), findsOneWidget);
    expect(find.text('AI suggestions'), findsOneWidget);
    expect(find.text('Microphone access'), findsOneWidget);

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
