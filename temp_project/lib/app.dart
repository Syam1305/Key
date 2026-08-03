import 'package:flutter/material.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// The companion app's root widget — separated from `main.dart` so
/// `main.dart` stays a pure entrypoint (parse env, wire crash reporting,
/// call `runApp`) and this file stays a pure widget definition. Splitting
/// these also lets widget/integration tests import just `AiSmartKeyboardApp`
/// without pulling in `main()`'s side effects.
class AiSmartKeyboardApp extends StatelessWidget {
  const AiSmartKeyboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AI Smart Keyboard Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: AppRouter.router,
    );
  }
}
