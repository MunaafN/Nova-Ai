import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../repositories/ai_provider_repository.dart';

class SetActiveProvider {
  final AIProviderRepository repository;

  SetActiveProvider(this.repository);

  Future<Result<void, Failure>> call(String id) {
    return repository.setActiveProvider(id);
  }
}
