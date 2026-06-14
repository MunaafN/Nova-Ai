import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/conversation_entity.dart';
import '../repositories/conversation_repository.dart';

class CreateConversation {
  final ConversationRepository repository;

  CreateConversation(this.repository);

  Future<Result<void, Failure>> call(ConversationEntity conversation) {
    return repository.saveConversation(conversation);
  }
}
