import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/message_entity.dart';
import '../repositories/message_repository.dart';

class GetMessages {
  final MessageRepository repository;

  GetMessages(this.repository);

  Future<Result<List<MessageEntity>, Failure>> call(String conversationId) {
    return repository.getMessagesForConversation(conversationId);
  }
}
