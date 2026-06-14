import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/conversation_entity.dart';
import '../repositories/conversation_repository.dart';

class GetConversations {
  final ConversationRepository repository;

  GetConversations(this.repository);

  Future<Result<List<ConversationEntity>, Failure>> call() {
    return repository.getConversations();
  }
}
