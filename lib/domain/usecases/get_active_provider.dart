import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/ai_provider_entity.dart';
import '../repositories/ai_provider_repository.dart';

class GetActiveProvider {
  final AIProviderRepository repository;

  GetActiveProvider(this.repository);

  Future<Result<AIProviderEntity?, Failure>> call() {
    return repository.getActiveProvider();
  }
}
