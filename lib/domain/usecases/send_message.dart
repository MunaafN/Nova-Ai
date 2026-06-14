import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/message_entity.dart';
import '../entities/ai_provider_entity.dart';
import '../repositories/message_repository.dart';

class SendMessage {
  final MessageRepository repository;

  SendMessage(this.repository);

  // 1. Save user's message locally first
  Future<Result<void, Failure>> saveMessageLocally(MessageEntity message) {
    return repository.saveMessage(message);
  }

  // 2. Query the remote API to fetch the response and store it
  Future<Result<MessageEntity, Failure>> call({
    required AIProviderEntity provider,
    required List<MessageEntity> history,
    required String conversationId,
  }) {
    return repository.sendChatPrompt(
      provider: provider,
      history: history,
      conversationId: conversationId,
    );
  }
}
