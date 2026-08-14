import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/monitoring/crash_reporting.dart';
import 'keyboard_entry.dart' as keyboard_entry;

void main() {
  CrashReporting.run(
    () => const ProviderScope(
      child: AiSmartKeyboardApp(),
    ),
  );
}

/// Entry point used by the Android Input Method Service.
///
/// This wrapper is intentionally defined in the root Dart library so
/// Flutter can resolve `keyboardMain` as the secondary entrypoint.
@pragma('vm:entry-point')
void keyboardMain() {
  keyboard_entry.keyboardMain();
}
