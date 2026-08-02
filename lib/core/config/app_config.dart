enum AppEnvironment { dev, staging, prod }

class AppConfig {
  final AppEnvironment environment;
  final bool enableVerboseLogging;
  final String apiBaseUrl;

  const AppConfig({
    required this.environment,
    required this.enableVerboseLogging,
    required this.apiBaseUrl,
  });

  static const dev = AppConfig(
    environment: AppEnvironment.dev,
    enableVerboseLogging: true,
    apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
  );

  static const prod = AppConfig(
    environment: AppEnvironment.prod,
    enableVerboseLogging: false,
    apiBaseUrl: 'https://api.aismartkeyboard.pro/api/v1',
  );

  bool get isProd => environment == AppEnvironment.prod;
}
