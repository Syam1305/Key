import 'package:shared_preferences/shared_preferences.dart';

/// Talks to `SharedPreferences` directly. This is the only file in the
/// app allowed to import `shared_preferences` — everything else goes
/// through `KeyboardSettingsRepository`.
class KeyboardSettingsLocalDataSource {
  static const _kAiSuggestions = 'kb_ai_suggestions_enabled';
  static const _kHaptics = 'kb_haptics_enabled';
  static const _kThemeId = 'kb_active_theme_id';

  Future<Map<String, Object?>> read() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      _kAiSuggestions: prefs.getBool(_kAiSuggestions),
      _kHaptics: prefs.getBool(_kHaptics),
      _kThemeId: prefs.getString(_kThemeId),
    };
  }

  Future<void> write({
    required bool aiSuggestionsEnabled,
    required bool hapticsEnabled,
    required String activeThemeId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAiSuggestions, aiSuggestionsEnabled);
    await prefs.setBool(_kHaptics, hapticsEnabled);
    await prefs.setString(_kThemeId, activeThemeId);
  }

  static String get aiSuggestionsKey => _kAiSuggestions;
  static String get hapticsKey => _kHaptics;
  static String get themeIdKey => _kThemeId;
}
