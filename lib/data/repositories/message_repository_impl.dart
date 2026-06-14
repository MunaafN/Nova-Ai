import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/ai_provider_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/message_repository.dart';
import '../datasources/local/message_local_data_source.dart';
import '../datasources/remote/ai_remote_data_source.dart';
import '../models/message_model.dart';

class MessageRepositoryImpl implements MessageRepository {
  final MessageLocalDataSource localDataSource;
  final AIRemoteDataSource remoteDataSource;

  MessageRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Result<List<MessageEntity>, Failure>> getMessagesForConversation(
    String conversationId,
  ) async {
    try {
      final models = await localDataSource.getMessagesForConversation(
        conversationId,
      );
      final entities = models.map((m) => m.toEntity()).toList();
      return Success(entities);
    } catch (e) {
      return FailureResult(
        CacheFailure('Failed to load messages from local storage: $e'),
      );
    }
  }

  @override
  Future<Result<void, Failure>> saveMessage(MessageEntity message) async {
    try {
      final model = MessageModel.fromEntity(message);
      await localDataSource.saveMessage(model);
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to save message: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> clearMessagesForConversation(
    String conversationId,
  ) async {
    try {
      await localDataSource.clearMessagesForConversation(conversationId);
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to clear messages: $e'));
    }
  }

  @override
  Future<Result<MessageEntity, Failure>> sendChatPrompt({
    required AIProviderEntity provider,
    required List<MessageEntity> history,
    required String conversationId,
  }) async {
    try {
      // 1. Trigger the remote model completion
      final MessageModel responseModel = await remoteDataSource.sendMessage(
        provider: provider,
        history: history,
        conversationId: conversationId,
      );

      // 2. Save the assistant's response to the database
      await localDataSource.saveMessage(responseModel);

      // 3. Return the response entity
      return Success(responseModel.toEntity());
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure('Connection error: $e'));
    }
  }
}
