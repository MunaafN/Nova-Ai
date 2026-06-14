import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../constants/constants.dart';

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await db.delete(
          'ai_providers',
          where: 'id = ? OR id LIKE ? OR id LIKE ?',
          whereArgs: [
            'openrouter-custom',
            'openrouter_custom%',
            'openrouter-custom%',
          ],
        );
        final activeList = await db.query(
          'ai_providers',
          where: 'isActive = ?',
          whereArgs: [1],
          limit: 1,
        );
        if (activeList.isEmpty) {
          await db.update(
            'ai_providers',
            {'isActive': 1},
            where: 'id = ?',
            whereArgs: [AppConstants.providerOpenAI],
          );
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Create conversations table
    await db.execute('''
      CREATE TABLE conversations(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        activeProviderId TEXT NOT NULL
      )
    ''');

    // 2. Create messages table
    await db.execute('''
      CREATE TABLE messages(
        id TEXT PRIMARY KEY,
        conversationId TEXT NOT NULL,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (conversationId) REFERENCES conversations (id) ON DELETE CASCADE
      )
    ''');

    // 3. Create AI providers table
    await db.execute('''
      CREATE TABLE ai_providers(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        baseUrl TEXT NOT NULL,
        apiKey TEXT NOT NULL,
        model TEXT NOT NULL,
        isActive INTEGER NOT NULL
      )
    ''');

    // 4. Seed default providers
    await _seedProviders(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute(
          'ALTER TABLE conversations ADD COLUMN updatedAt TEXT NOT NULL DEFAULT ""',
        );
        await db.execute('UPDATE conversations SET updatedAt = createdAt');
      } catch (_) {
        // Handle gracefully if database column already exists
      }
    }
  }

  Future<void> _seedProviders(Database db) async {
    final defaultProviders = [
      {
        'id': AppConstants.providerOpenAI,
        'name': 'OpenAI',
        'baseUrl': AppConstants.defaultOpenBaseUrl,
        'apiKey': '',
        'model': 'gpt-4o-mini',
        'isActive': 1, // Activated by default
      },
      {
        'id': AppConstants.providerGemini,
        'name': 'Google Gemini',
        'baseUrl': AppConstants.defaultGeminiBaseUrl,
        'apiKey': '',
        'model': 'gemini-1.5-flash',
        'isActive': 0,
      },
      {
        'id': AppConstants.providerOpenRouter,
        'name': 'OpenRouter',
        'baseUrl': AppConstants.defaultOpenRouterBaseUrl,
        'apiKey': '',
        'model': 'meta-llama/llama-3-8b-instruct:free',
        'isActive': 0,
      },
      {
        'id': AppConstants.providerLMStudio,
        'name': 'LM Studio (Local)',
        'baseUrl': AppConstants.defaultLMStudioBaseUrl,
        'apiKey': '',
        'model': 'meta-llama-3-8b-instruct',
        'isActive': 0,
      },
    ];

    final batch = db.batch();
    for (var provider in defaultProviders) {
      batch.insert('ai_providers', provider);
    }
    await batch.commit();
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
