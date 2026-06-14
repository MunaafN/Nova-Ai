import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../entities/conversation_entity.dart';

abstract class ConversationRepository {
  Future<Result<List<ConversationEntity>, Failure>> getConversations();
  Future<Result<void, Failure>> saveConversation(
    ConversationEntity conversation,
  );
  Future<Result<void, Failure>> deleteConversation(String id);
  Future<Result<ConversationEntity?, Failure>> getConversationById(String id);
}
