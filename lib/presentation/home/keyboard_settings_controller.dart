import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/providers.dart';
import '../../core/utils/app_logger.dart';
import '../../domain/entities/keyboard_settings.dart';

const _log = AppLogger('KeyboardSettingsController');

/// The only place presentation code touches settings state. Screens call
/// `ref.watch(keyboardSettingsControllerProvider)` for the current
/// `AsyncValue<KeyboardSettings>`, and call methods here to mutate — they
/// never call the repository directly.
class KeyboardSettingsController extends AsyncNotifier<KeyboardSettings> {
  @override
  Future<KeyboardSettings> build() async {
    final repo = ref.watch(keyboardSettingsRepositoryProvider);
    final result = await repo.load();
    return result.when(
      success: (value) => value,
      failure: (f) {
        _log.warn('Falling back to defaults: ${f.message}');
        return KeyboardSettings.defaults;
      },
    );
  }

  Future<void> setAiSuggestionsEnabled(bool enabled) async {
    final current = state.valueOrNull ?? KeyboardSettings.defaults;
    final updated = current.copyWith(aiSuggestionsEnabled: enabled);
    state = AsyncData(updated); // optimistic update
    final repo = ref.read(keyboardSettingsRepositoryProvider);
    final result = await repo.save(updated);
    result.when(
      success: (_) {},
      failure: (f) => _log.error('Failed to persist setting: ${f.message}'),
    );
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    final current = state.valueOrNull ?? KeyboardSettings.defaults;
    final updated = current.copyWith(hapticsEnabled: enabled);
    state = AsyncData(updated);
    await ref.read(keyboardSettingsRepositoryProvider).save(updated);
  }
}

final keyboardSettingsControllerProvider =
    AsyncNotifierProvider<KeyboardSettingsController, KeyboardSettings>(
  KeyboardSettingsController.new,
);
