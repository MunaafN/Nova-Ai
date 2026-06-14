import 'message_local_data_source.dart';
import '../../models/message_model.dart';

class MessageWebDataSourceImpl implements MessageLocalDataSource {
  static final Map<String, List<MessageModel>> _messages = {};

  @override
  Future<List<MessageModel>> getMessagesForConversation(
    String conversationId,
  ) async {
    final list = _messages[conversationId] ?? [];
    // Sort ascending by date
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return List.from(list);
  }

  @override
  Future<void> saveMessage(MessageModel message) async {
    final list = _messages[message.conversationId] ?? [];
    list.removeWhere((m) => m.id == message.id);
    list.add(message);
    _messages[message.conversationId] = list;
  }

  @override
  Future<void> clearMessagesForConversation(String conversationId) async {
    _messages.remove(conversationId);
  }
}
