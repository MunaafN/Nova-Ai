import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/dependency_injection/injection_container.dart' as di;
import 'core/dependency_injection/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'presentation/blocs/chat/chat_bloc.dart';
import 'presentation/blocs/conversation/conversation_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';
import 'presentation/blocs/settings/settings_state.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load Environment Configs
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('Could not load .env file: $e');
  }

  // 2. Initialize Dependency Injection
  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsBloc>(create: (context) => sl<SettingsBloc>()),
        BlocProvider<ConversationBloc>(
          create: (context) => sl<ConversationBloc>(),
        ),
        BlocProvider<ChatBloc>(create: (context) => sl<ChatBloc>()),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        buildWhen: (previous, current) =>
            previous.themeMode != current.themeMode,
        builder: (context, state) {
          return MaterialApp(
            title: 'Nova Ai',
            debugShowCheckedModeBanner: false,

            // Themes configuration
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,

            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
