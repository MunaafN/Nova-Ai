import 'package:sqflite/sqflite.dart';
import '../../models/message_model.dart';
import '../../../core/services/database_helper.dart';

abstract class MessageLocalDataSource {
  Future<List<MessageModel>> getMessagesForConversation(String conversationId);
  Future<void> saveMessage(MessageModel message);
  Future<void> clearMessagesForConversation(String conversationId);
}

class MessageLocalDataSourceImpl implements MessageLocalDataSource {
  final DatabaseHelper dbHelper;

  MessageLocalDataSourceImpl(this.dbHelper);

  @override
  Future<List<MessageModel>> getMessagesForConversation(
    String conversationId,
  ) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'conversationId = ?',
      whereArgs: [conversationId],
      orderBy: 'createdAt ASC',
    );
    return List.generate(maps.length, (i) => MessageModel.fromMap(maps[i]));
  }

  @override
  Future<void> saveMessage(MessageModel message) async {
    final db = await dbHelper.database;
    await db.insert(
      'messages',
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    // Update the conversation's updatedAt field to ensure correct sorting order
    await db.update(
      'conversations',
      {'updatedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [message.conversationId],
    );
  }

  @override
  Future<void> clearMessagesForConversation(String conversationId) async {
    final db = await dbHelper.database;
    await db.delete(
      'messages',
      where: 'conversationId = ?',
      whereArgs: [conversationId],
    );
  }
}
