import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/ai_provider_entity.dart';

abstract class AIProviderRepository {
  Future<Result<List<AIProviderEntity>, Failure>> getProviders();
  Future<Result<AIProviderEntity?, Failure>> getProviderById(String id);
  Future<Result<AIProviderEntity?, Failure>> getActiveProvider();
  Future<Result<void, Failure>> saveProvider(AIProviderEntity provider);
  Future<Result<void, Failure>> setActiveProvider(String id);
  Future<Result<bool, Failure>> testConnection(AIProviderEntity provider);
}
