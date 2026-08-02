import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/monitoring/crash_reporting.dart';

void main() {
  CrashReporting.run(() => const ProviderScope(child: AiSmartKeyboardApp()));
}
