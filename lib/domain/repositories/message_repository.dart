import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/message_entity.dart';
import '../entities/ai_provider_entity.dart';

abstract class MessageRepository {
  Future<Result<List<MessageEntity>, Failure>> getMessagesForConversation(
    String conversationId,
  );
  Future<Result<void, Failure>> saveMessage(MessageEntity message);
  Future<Result<void, Failure>> clearMessagesForConversation(
    String conversationId,
  );
  Future<Result<MessageEntity, Failure>> sendChatPrompt({
    required AIProviderEntity provider,
    required List<MessageEntity> history,
    required String conversationId,
  });
}
