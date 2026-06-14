import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/local/conversation_local_data_source.dart';
import '../models/conversation_model.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  final ConversationLocalDataSource localDataSource;

  ConversationRepositoryImpl(this.localDataSource);

  @override
  Future<Result<List<ConversationEntity>, Failure>> getConversations() async {
    try {
      final models = await localDataSource.getConversations();
      final entities = models.map((m) => m.toEntity()).toList();
      return Success(entities);
    } catch (e) {
      return FailureResult(
        CacheFailure('Failed to load conversations from local storage: $e'),
      );
    }
  }

  @override
  Future<Result<void, Failure>> saveConversation(
    ConversationEntity conversation,
  ) async {
    try {
      final model = ConversationModel.fromEntity(conversation);
      await localDataSource.saveConversation(model);
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to save conversation: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> deleteConversation(String id) async {
    try {
      await localDataSource.deleteConversation(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to delete conversation: $e'));
    }
  }

  @override
  Future<Result<ConversationEntity?, Failure>> getConversationById(
    String id,
  ) async {
    try {
      final model = await localDataSource.getConversationById(id);
      return Success(model?.toEntity());
    } catch (e) {
      return FailureResult(
        CacheFailure('Failed to fetch conversation by id: $e'),
      );
    }
  }
}
