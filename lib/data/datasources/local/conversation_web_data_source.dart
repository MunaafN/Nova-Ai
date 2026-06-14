import 'conversation_local_data_source.dart';
import '../../models/conversation_model.dart';

class ConversationWebDataSourceImpl implements ConversationLocalDataSource {
  static final List<ConversationModel> _conversations = [];

  @override
  Future<List<ConversationModel>> getConversations() async {
    // Sort descending by date
    _conversations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.from(_conversations);
  }

  @override
  Future<void> saveConversation(ConversationModel conversation) async {
    _conversations.removeWhere((c) => c.id == conversation.id);
    _conversations.add(conversation);
  }

  @override
  Future<void> deleteConversation(String id) async {
    _conversations.removeWhere((c) => c.id == id);
  }

  @override
  Future<ConversationModel?> getConversationById(String id) async {
    try {
      return _conversations.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
