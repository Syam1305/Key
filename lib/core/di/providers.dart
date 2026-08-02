import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../../data/datasources/local/keyboard_settings_local_datasource.dart';
import '../../data/repositories/keyboard_settings_repository_impl.dart';
import '../../domain/repositories/keyboard_settings_repository.dart';

/// Riverpod IS the DI container (see Phase 1 Flutter architecture doc).
/// No `get_it`, no service locators — every dependency is a `Provider`
/// that composes concrete implementations behind domain interfaces.

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.dev);

final keyboardSettingsLocalDataSourceProvider =
    Provider<KeyboardSettingsLocalDataSource>(
  (ref) => KeyboardSettingsLocalDataSource(),
);

/// UI and use-case code depend on this — the abstract interface — never
/// on `KeyboardSettingsRepositoryImpl` directly.
final keyboardSettingsRepositoryProvider =
    Provider<KeyboardSettingsRepository>((ref) {
  final local = ref.watch(keyboardSettingsLocalDataSourceProvider);
  return KeyboardSettingsRepositoryImpl(local);
});
