import '../../core/utils/result.dart';
import '../entities/keyboard_settings.dart';

/// `presentation` and `domain` code against this interface only — never
/// against `KeyboardSettingsRepositoryImpl` directly. This is what makes
/// the data source swappable (local-only today, synced to Supabase from
/// Phase 10 onward) without touching any UI code.
abstract class KeyboardSettingsRepository {
  Future<Result<KeyboardSettings>> load();
  Future<Result<KeyboardSettings>> save(KeyboardSettings settings);
}
