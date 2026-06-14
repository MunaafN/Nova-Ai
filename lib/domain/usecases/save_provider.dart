import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/ai_provider_entity.dart';
import '../repositories/ai_provider_repository.dart';

class SaveProvider {
  final AIProviderRepository repository;

  SaveProvider(this.repository);

  Future<Result<void, Failure>> call(AIProviderEntity provider) {
    return repository.saveProvider(provider);
  }
}
