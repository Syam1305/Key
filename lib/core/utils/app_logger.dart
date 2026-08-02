import 'package:flutter/foundation.dart';

/// Thin wrapper so feature code never calls `print`/`debugPrint` directly —
/// gives us one seam to redirect to Crashlytics/Sentry in Phase 12
/// (Deployment: monitoring & crash reporting) without touching call sites.
class AppLogger {
  final String tag;
  const AppLogger(this.tag);

  void info(String message) => _log('INFO', message);
  void warn(String message) => _log('WARN', message);
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log('ERROR', message);
    if (error != null) _log('ERROR', error.toString());
  }

  void _log(String level, String message) {
    if (kReleaseMode) {
      return; // no-op in release; real builds ship remote logging in Phase 12
    }
    debugPrint('[$level][$tag] $message');
  }
}
