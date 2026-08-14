import 'package:ai_smart_keyboard_pro/core/config/app_config.dart';
import 'package:ai_smart_keyboard_pro/data/repositories/ai_repository_http_impl.dart';
import 'package:ai_smart_keyboard_pro/data/repositories/ai_repository_mock_impl.dart';
import 'package:ai_smart_keyboard_pro/domain/repositories/ai_repository.dart';

enum AIProvider { mock, live }

class AIRepositoryFactory {
  AIRepositoryFactory._();

  static AIProvider _provider = AIProvider.live;

  static void setProvider(AIProvider provider) {
    _provider = provider;
  }

  static AIRepository create() {
    switch (_provider) {
      case AIProvider.mock:
        return AIRepositoryMockImpl();

      case AIProvider.live:
        return AIRepositoryHttpImpl(baseUrl: AppConfig.dev.apiBaseUrl);
    }
  }
}
