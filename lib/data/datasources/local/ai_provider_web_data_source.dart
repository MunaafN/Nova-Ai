import 'ai_provider_local_data_source.dart';
import '../../models/ai_provider_model.dart';
import '../../../core/constants/constants.dart';

class AIProviderWebDataSourceImpl implements AIProviderLocalDataSource {
  static final List<AIProviderModel> _providers = [
    const AIProviderModel(
      id: AppConstants.providerOpenAI,
      name: 'OpenAI',
      baseUrl: AppConstants.defaultOpenBaseUrl,
      apiKey: '',
      model: 'gpt-4o-mini',
      isActive: true,
    ),
    const AIProviderModel(
      id: AppConstants.providerGemini,
      name: 'Google Gemini',
      baseUrl: AppConstants.defaultGeminiBaseUrl,
      apiKey: '',
      model: 'gemini-1.5-flash',
      isActive: false,
    ),
    const AIProviderModel(
      id: AppConstants.providerOpenRouter,
      name: 'OpenRouter',
      baseUrl: AppConstants.defaultOpenRouterBaseUrl,
      apiKey: '',
      model: 'meta-llama/llama-3-8b-instruct:free',
      isActive: false,
    ),
    const AIProviderModel(
      id: AppConstants.providerLMStudio,
      name: 'LM Studio (Local)',
      baseUrl: AppConstants.defaultLMStudioBaseUrl,
      apiKey: '',
      model: 'meta-llama-3-8b-instruct',
      isActive: false,
    ),
  ];

  @override
  Future<List<AIProviderModel>> getProviders() async {
    return List.from(_providers);
  }

  @override
  Future<AIProviderModel?> getProviderById(String id) async {
    try {
      return _providers.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AIProviderModel?> getActiveProvider() async {
    try {
      return _providers.firstWhere((p) => p.isActive);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveProvider(AIProviderModel provider) async {
    final index = _providers.indexWhere((p) => p.id == provider.id);
    if (index != -1) {
      _providers[index] = provider;
    } else {
      _providers.add(provider);
    }
  }

  @override
  Future<void> setActiveProvider(String id) async {
    for (var i = 0; i < _providers.length; i++) {
      final p = _providers[i];
      _providers[i] = AIProviderModel(
        id: p.id,
        name: p.name,
        baseUrl: p.baseUrl,
        apiKey: p.apiKey,
        model: p.model,
        isActive: p.id == id,
      );
    }
  }
}
