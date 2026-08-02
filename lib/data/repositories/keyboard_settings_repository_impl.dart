import '../../core/utils/result.dart';
import '../../domain/entities/keyboard_settings.dart';
import '../../domain/repositories/keyboard_settings_repository.dart';
import '../datasources/local/keyboard_settings_local_datasource.dart';

class KeyboardSettingsRepositoryImpl implements KeyboardSettingsRepository {
  final KeyboardSettingsLocalDataSource _local;

  KeyboardSettingsRepositoryImpl(this._local);

  @override
  Future<Result<KeyboardSettings>> load() async {
    try {
      final raw = await _local.read();
      const defaults = KeyboardSettings.defaults;
      return Success(
        KeyboardSettings(
          aiSuggestionsEnabled:
              raw[KeyboardSettingsLocalDataSource.aiSuggestionsKey] as bool? ??
                  defaults.aiSuggestionsEnabled,
          hapticsEnabled:
              raw[KeyboardSettingsLocalDataSource.hapticsKey] as bool? ??
                  defaults.hapticsEnabled,
          activeThemeId:
              raw[KeyboardSettingsLocalDataSource.themeIdKey] as String? ??
                  defaults.activeThemeId,
        ),
      );
    } catch (e) {
      return Failure('Could not load keyboard settings', cause: e);
    }
  }

  @override
  Future<Result<KeyboardSettings>> save(KeyboardSettings settings) async {
    try {
      await _local.write(
        aiSuggestionsEnabled: settings.aiSuggestionsEnabled,
        hapticsEnabled: settings.hapticsEnabled,
        activeThemeId: settings.activeThemeId,
      );
      return Success(settings);
    } catch (e) {
      return Failure('Could not save keyboard settings', cause: e);
    }
  }
}
