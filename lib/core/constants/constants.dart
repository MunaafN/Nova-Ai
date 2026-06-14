class AppConstants {
  // Database Configuration
  static const String databaseName = 'nova_ai.db';
  static const int databaseVersion = 2;

  // SharedPreferences Keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyActiveProviderId = 'active_provider_id';

  // AI Provider Types
  static const String providerOpenAI = 'openai';
  static const String providerGemini = 'gemini';
  static const String providerOpenRouter = 'openrouter';
  static const String providerLMStudio = 'lmstudio';

  // Default API Endpoints
  static const String defaultOpenBaseUrl = 'https://api.openai.com/v1';
  static const String defaultGeminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  static const String defaultOpenRouterBaseUrl = 'https://openrouter.ai/api/v1';
  static const String defaultLMStudioBaseUrl = 'http://localhost:1234/v1';

  // Shimmer Colors
  static const int shimmerDurationMs = 1500;
}
