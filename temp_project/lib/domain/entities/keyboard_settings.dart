/// Pure Dart entity — no Flutter import here on purpose (domain/ never
/// imports package:flutter).
class KeyboardSettings {
  final bool aiSuggestionsEnabled;
  final bool hapticsEnabled;
  final String activeThemeId;

  const KeyboardSettings({
    required this.aiSuggestionsEnabled,
    required this.hapticsEnabled,
    required this.activeThemeId,
  });

  static const defaults = KeyboardSettings(
    aiSuggestionsEnabled: true,
    hapticsEnabled: true,
    activeThemeId: 'dark_default',
  );

  KeyboardSettings copyWith({
    bool? aiSuggestionsEnabled,
    bool? hapticsEnabled,
    String? activeThemeId,
  }) {
    return KeyboardSettings(
      aiSuggestionsEnabled: aiSuggestionsEnabled ?? this.aiSuggestionsEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      activeThemeId: activeThemeId ?? this.activeThemeId,
    );
  }
}
