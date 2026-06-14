import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/ai_provider_entity.dart';
import '../repositories/ai_provider_repository.dart';

class TestProviderConnection {
  final AIProviderRepository repository;

  TestProviderConnection(this.repository);

  Future<Result<bool, Failure>> call(AIProviderEntity provider) {
    return repository.testConnection(provider);
  }
}
