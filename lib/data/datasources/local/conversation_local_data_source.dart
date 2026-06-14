import 'package:sqflite/sqflite.dart';
import '../../models/conversation_model.dart';
import '../../../core/services/database_helper.dart';

abstract class ConversationLocalDataSource {
  Future<List<ConversationModel>> getConversations();
  Future<void> saveConversation(ConversationModel conversation);
  Future<void> deleteConversation(String id);
  Future<ConversationModel?> getConversationById(String id);
}

class ConversationLocalDataSourceImpl implements ConversationLocalDataSource {
  final DatabaseHelper dbHelper;

  ConversationLocalDataSourceImpl(this.dbHelper);

  @override
  Future<List<ConversationModel>> getConversations() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'conversations',
      orderBy: 'updatedAt DESC',
    );
    return List.generate(
      maps.length,
      (i) => ConversationModel.fromMap(maps[i]),
    );
  }

  @override
  Future<void> saveConversation(ConversationModel conversation) async {
    final db = await dbHelper.database;
    await db.insert(
      'conversations',
      conversation.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteConversation(String id) async {
    final db = await dbHelper.database;
    await db.delete('conversations', where: 'id = ?', whereArgs: [id]);
    // Cascade delete messages
    await db.delete('messages', where: 'conversationId = ?', whereArgs: [id]);
  }

  @override
  Future<ConversationModel?> getConversationById(String id) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'conversations',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ConversationModel.fromMap(maps.first);
    }
    return null;
  }
}
