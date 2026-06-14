import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../repositories/conversation_repository.dart';

class DeleteConversation {
  final ConversationRepository repository;

  DeleteConversation(this.repository);

  Future<Result<void, Failure>> call(String id) {
    return repository.deleteConversation(id);
  }
}
