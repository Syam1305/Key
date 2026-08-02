import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'presentation/ime_keyboard/ime_keyboard_view.dart';

/// Separate Dart entrypoint from the companion app's `main()`. This is
/// what `FlutterEngineProvider.kt` executes via
/// `DartExecutor.DartEntrypoint(bundlePath, "keyboardMain")`. It runs in
/// its own FlutterEngine, embedded directly into the IME's input view —
/// entirely independent of the companion app's engine/navigation stack
/// (see Phase 1: "Split: Companion App vs. Keyboard-Embedded UI").
///
/// `vm:entry-point` is required so Dart's tree-shaker/AOT compiler doesn't
/// strip this function in release builds — the Android side calls it by
/// name, not through a normal Dart import graph.
@pragma('vm:entry-point')
void keyboardMain() {
  runApp(const _ImeRoot());
}

class _ImeRoot extends StatelessWidget {
  const _ImeRoot();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const Material(
        color: Colors.transparent,
        child: ImeKeyboardView(),
      ),
    );
  }
}
