import 'package:ai_smart_keyboard_pro/data/repositories/ai_repository_mock_impl.dart';
import 'package:ai_smart_keyboard_pro/domain/repositories/ai_repository.dart';

/// Available AI providers.
///
/// In the future these can map to:
/// - OpenAI
/// - Gemini
/// - Claude
/// - Local LLM
/// - Mock
enum AIProvider {
  mock,
  openAI,
  gemini,
  claude,
}

/// Factory responsible for creating AI repository implementations.
///
/// Currently only the mock implementation exists.
/// Other providers can be plugged in later without changing the UI.
class AIRepositoryFactory {
  AIRepositoryFactory._();

  static AIProvider _provider = AIProvider.mock;

  /// Change the active provider.
  static void setProvider(AIProvider provider) {
    _provider = provider;
  }

  /// Returns the currently selected AI repository.
  static AIRepository create() {
    switch (_provider) {
      case AIProvider.mock:
        return AIRepositoryMockImpl();

      case AIProvider.openAI:
        // TODO: return OpenAIRepositoryImpl();
        return AIRepositoryMockImpl();

      case AIProvider.gemini:
        // TODO: return GeminiRepositoryImpl();
        return AIRepositoryMockImpl();

      case AIProvider.claude:
        // TODO: return ClaudeRepositoryImpl();
        return AIRepositoryMockImpl();
    }
  }
}
