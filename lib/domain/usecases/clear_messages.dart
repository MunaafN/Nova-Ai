import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../repositories/message_repository.dart';

class ClearMessages {
  final MessageRepository repository;

  ClearMessages(this.repository);

  Future<Result<void, Failure>> call(String conversationId) {
    return repository.clearMessagesForConversation(conversationId);
  }
}
