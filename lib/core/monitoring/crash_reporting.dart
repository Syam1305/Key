import 'package:flutter/material.dart';

/// Temporary crash reporting implementation.
///
/// Sentry has been disabled until the Android/Kotlin compatibility
/// issue is resolved.
class CrashReporting {
  CrashReporting._();

  static Future<void> run(
    Widget Function() appBuilder,
  ) async {
    WidgetsFlutterBinding.ensureInitialized();

    runApp(appBuilder());
  }
}
