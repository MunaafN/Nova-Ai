import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/ai_provider_entity.dart';
import '../../domain/repositories/ai_provider_repository.dart';
import '../datasources/local/ai_provider_local_data_source.dart';
import '../datasources/remote/ai_remote_data_source.dart';
import '../models/ai_provider_model.dart';

class AIProviderRepositoryImpl implements AIProviderRepository {
  final AIProviderLocalDataSource localDataSource;
  final AIRemoteDataSource remoteDataSource;

  AIProviderRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Result<List<AIProviderEntity>, Failure>> getProviders() async {
    try {
      final models = await localDataSource.getProviders();
      final entities = models.map((m) => m.toEntity()).toList();
      return Success(entities);
    } catch (e) {
      return FailureResult(
        CacheFailure('Failed to load AI providers from storage: $e'),
      );
    }
  }

  @override
  Future<Result<AIProviderEntity?, Failure>> getProviderById(String id) async {
    try {
      final model = await localDataSource.getProviderById(id);
      return Success(model?.toEntity());
    } catch (e) {
      return FailureResult(
        CacheFailure('Failed to fetch AI provider config: $e'),
      );
    }
  }

  @override
  Future<Result<AIProviderEntity?, Failure>> getActiveProvider() async {
    try {
      final model = await localDataSource.getActiveProvider();
      return Success(model?.toEntity());
    } catch (e) {
      return FailureResult(
        CacheFailure('Failed to fetch active AI provider: $e'),
      );
    }
  }

  @override
  Future<Result<void, Failure>> saveProvider(AIProviderEntity provider) async {
    try {
      final model = AIProviderModel.fromEntity(provider);
      await localDataSource.saveProvider(model);
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to update AI provider: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> setActiveProvider(String id) async {
    try {
      await localDataSource.setActiveProvider(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(
        CacheFailure('Failed to switch active AI provider: $e'),
      );
    }
  }

  @override
  Future<Result<bool, Failure>> testConnection(
    AIProviderEntity provider,
  ) async {
    try {
      final success = await remoteDataSource.testConnection(provider);
      return Success(success);
    } catch (e) {
      return FailureResult(ServerFailure('Connection verification failed: $e'));
    }
  }
}
