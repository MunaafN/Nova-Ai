import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../services/database_helper.dart';

// Data sources
import '../../data/datasources/local/conversation_local_data_source.dart';
import '../../data/datasources/local/conversation_web_data_source.dart';
import '../../data/datasources/local/message_local_data_source.dart';
import '../../data/datasources/local/message_web_data_source.dart';
import '../../data/datasources/local/ai_provider_local_data_source.dart';
import '../../data/datasources/local/ai_provider_web_data_source.dart';
import '../../data/datasources/remote/ai_remote_data_source.dart';

// Repositories
import '../../domain/repositories/conversation_repository.dart';
import '../../domain/repositories/message_repository.dart';
import '../../domain/repositories/ai_provider_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../data/repositories/conversation_repository_impl.dart';
import '../../data/repositories/message_repository_impl.dart';
import '../../data/repositories/ai_provider_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';

// Use cases
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/create_conversation.dart';
import '../../domain/usecases/delete_conversation.dart';
import '../../domain/usecases/get_messages.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/clear_messages.dart';
import '../../domain/usecases/get_providers.dart';
import '../../domain/usecases/save_provider.dart';
import '../../domain/usecases/set_active_provider.dart';
import '../../domain/usecases/get_active_provider.dart';
import '../../domain/usecases/test_provider_connection.dart';
import '../../domain/usecases/get_theme_mode.dart';
import '../../domain/usecases/save_theme_mode.dart';

// Blocs
import '../../presentation/blocs/settings/settings_bloc.dart';
import '../../presentation/blocs/conversation/conversation_bloc.dart';
import '../../presentation/blocs/chat/chat_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  // Blocs
  sl.registerFactory(
    () => SettingsBloc(
      getThemeMode: sl(),
      saveThemeMode: sl(),
      getProviders: sl(),
      getActiveProvider: sl(),
      saveProvider: sl(),
      setActiveProvider: sl(),
      testProviderConnection: sl(),
    ),
  );

  sl.registerFactory(
    () => ConversationBloc(
      getConversations: sl(),
      createConversation: sl(),
      deleteConversation: sl(),
    ),
  );

  sl.registerFactory(
    () => ChatBloc(getMessages: sl(), sendMessage: sl(), clearMessages: sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetConversations(sl()));
  sl.registerLazySingleton(() => CreateConversation(sl()));
  sl.registerLazySingleton(() => DeleteConversation(sl()));

  sl.registerLazySingleton(() => GetMessages(sl()));
  sl.registerLazySingleton(() => SendMessage(sl()));
  sl.registerLazySingleton(() => ClearMessages(sl()));

  sl.registerLazySingleton(() => GetProviders(sl()));
  sl.registerLazySingleton(() => SaveProvider(sl()));
  sl.registerLazySingleton(() => SetActiveProvider(sl()));
  sl.registerLazySingleton(() => GetActiveProvider(sl()));
  sl.registerLazySingleton(() => TestProviderConnection(sl()));

  sl.registerLazySingleton(() => GetThemeMode(sl()));
  sl.registerLazySingleton(() => SaveThemeMode(sl()));

  // Repositories
  sl.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<MessageRepository>(
    () => MessageRepositoryImpl(localDataSource: sl(), remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AIProviderRepository>(
    () =>
        AIProviderRepositoryImpl(localDataSource: sl(), remoteDataSource: sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );

  // Data sources
  if (kIsWeb) {
    sl.registerLazySingleton<ConversationLocalDataSource>(
      () => ConversationWebDataSourceImpl(),
    );
    sl.registerLazySingleton<MessageLocalDataSource>(
      () => MessageWebDataSourceImpl(),
    );
    sl.registerLazySingleton<AIProviderLocalDataSource>(
      () => AIProviderWebDataSourceImpl(),
    );
  } else {
    sl.registerLazySingleton<ConversationLocalDataSource>(
      () => ConversationLocalDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<MessageLocalDataSource>(
      () => MessageLocalDataSourceImpl(sl()),
    );
    sl.registerLazySingleton<AIProviderLocalDataSource>(
      () => AIProviderLocalDataSourceImpl(sl()),
    );
  }
  sl.registerLazySingleton<AIRemoteDataSource>(
    () => AIRemoteDataSourceImpl(sl()),
  );

  // Core services
  sl.registerLazySingleton(() => ApiClient());
  sl.registerLazySingleton(() => DatabaseHelper());

  // External / Third-party
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}
