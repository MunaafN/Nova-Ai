import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/ai_provider_entity.dart';
import '../repositories/ai_provider_repository.dart';

class GetProviders {
  final AIProviderRepository repository;

  GetProviders(this.repository);

  Future<Result<List<AIProviderEntity>, Failure>> call() {
    return repository.getProviders();
  }
}
