import 'package:sqflite/sqflite.dart';
import '../../models/ai_provider_model.dart';
import '../../../core/services/database_helper.dart';

abstract class AIProviderLocalDataSource {
  Future<List<AIProviderModel>> getProviders();
  Future<AIProviderModel?> getProviderById(String id);
  Future<AIProviderModel?> getActiveProvider();
  Future<void> saveProvider(AIProviderModel provider);
  Future<void> setActiveProvider(String id);
}

class AIProviderLocalDataSourceImpl implements AIProviderLocalDataSource {
  final DatabaseHelper dbHelper;

  AIProviderLocalDataSourceImpl(this.dbHelper);

  @override
  Future<List<AIProviderModel>> getProviders() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('ai_providers');
    return List.generate(maps.length, (i) => AIProviderModel.fromMap(maps[i]));
  }

  @override
  Future<AIProviderModel?> getProviderById(String id) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ai_providers',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return AIProviderModel.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<AIProviderModel?> getActiveProvider() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ai_providers',
      where: 'isActive = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return AIProviderModel.fromMap(maps.first);
    }
    return null;
  }

  @override
  Future<void> saveProvider(AIProviderModel provider) async {
    final db = await dbHelper.database;
    await db.insert(
      'ai_providers',
      provider.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> setActiveProvider(String id) async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      // Deactivate all providers
      await txn.update('ai_providers', {'isActive': 0});
      // Activate selected provider
      await txn.update(
        'ai_providers',
        {'isActive': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}
