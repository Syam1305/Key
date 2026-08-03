import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Centralized crash reporting for AI Smart Keyboard Pro.
///
/// Configure at build time:
///
/// flutter run \
///   --dart-define=SENTRY_DSN=https://your_dsn \
///   --dart-define=APP_ENV=development
///
/// or
///
/// flutter build apk \
///   --dart-define=SENTRY_DSN=https://your_dsn \
///   --dart-define=APP_ENV=production
class CrashReporting {
  CrashReporting._();

  static const String _dsn =
      String.fromEnvironment('SENTRY_DSN', defaultValue: '');

  static const String _environment =
      String.fromEnvironment('APP_ENV', defaultValue: 'development');

  static const double _traceSampleRate = 0.1;

  static Future<void> run(
    Widget Function() appBuilder,
  ) async {
    WidgetsFlutterBinding.ensureInitialized();

    // No monitoring configured.
    if (_dsn.isEmpty) {
      runZonedGuarded(
        () => runApp(appBuilder()),
        (error, stackTrace) {
          debugPrint('Unhandled error: $error');
          debugPrintStack(stackTrace: stackTrace);
        },
      );
      return;
    }

    await SentryFlutter.init(
      (options) {
        options.dsn = _dsn;

        options.environment = _environment;

        options.sendDefaultPii = false;

        options.tracesSampleRate = _traceSampleRate;

        options.attachScreenshot = false;
        // ignore: experimental_member_use
        options.attachViewHierarchy = false;

        options.enableAutoSessionTracking = true;

        options.debug = _environment != 'production';
      },
      appRunner: () {
        runZonedGuarded(
          () => runApp(appBuilder()),
          (error, stackTrace) async {
            await Sentry.captureException(
              error,
              stackTrace: stackTrace,
            );
          },
        );
      },
    );
  }
}
