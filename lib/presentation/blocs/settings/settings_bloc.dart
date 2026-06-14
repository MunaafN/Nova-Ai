import 'package:flutter_bloc/flutter_bloc.dart';
import 'settings_event.dart';
import 'settings_state.dart';
import '../../../domain/usecases/get_theme_mode.dart';
import '../../../domain/usecases/save_theme_mode.dart';
import '../../../domain/usecases/get_providers.dart';
import '../../../domain/usecases/get_active_provider.dart';
import '../../../domain/usecases/save_provider.dart';
import '../../../domain/usecases/set_active_provider.dart';
import '../../../domain/usecases/test_provider_connection.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetThemeMode getThemeMode;
  final SaveThemeMode saveThemeMode;
  final GetProviders getProviders;
  final GetActiveProvider getActiveProvider;
  final SaveProvider saveProvider;
  final SetActiveProvider setActiveProvider;
  final TestProviderConnection testProviderConnection;

  SettingsBloc({
    required this.getThemeMode,
    required this.saveThemeMode,
    required this.getProviders,
    required this.getActiveProvider,
    required this.saveProvider,
    required this.setActiveProvider,
    required this.testProviderConnection,
  }) : super(const SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateThemeMode>(_onUpdateThemeMode);
    on<SelectProvider>(_onSelectProvider);
    on<SaveProviderConfig>(_onSaveProviderConfig);
    on<TestProvider>(_onTestProvider);
    on<ResetTestResult>(_onResetTestResult);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(
      SettingsLoading(
        themeMode: state.themeMode,
        providers: state.providers,
        activeProvider: state.activeProvider,
        isTestingConnection: state.isTestingConnection,
        testConnectionResult: state.testConnectionResult,
      ),
    );

    final themeResult = await getThemeMode();
    if (themeResult.isFailure) {
      emit(
        SettingsError(
          themeResult.failureValue?.message ?? 'Failed to load theme mode',
          themeMode: state.themeMode,
          providers: state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    final providersResult = await getProviders();
    if (providersResult.isFailure) {
      emit(
        SettingsError(
          providersResult.failureValue?.message ?? 'Failed to load providers',
          themeMode: themeResult.successValue ?? state.themeMode,
          providers: state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    final activeProviderResult = await getActiveProvider();
    if (activeProviderResult.isFailure) {
      emit(
        SettingsError(
          activeProviderResult.failureValue?.message ??
              'Failed to load active provider',
          themeMode: themeResult.successValue ?? state.themeMode,
          providers: providersResult.successValue ?? state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    emit(
      SettingsLoaded(
        themeMode: themeResult.successValue ?? state.themeMode,
        providers: providersResult.successValue ?? state.providers,
        activeProvider: activeProviderResult.successValue,
      ),
    );
  }

  Future<void> _onUpdateThemeMode(
    UpdateThemeMode event,
    Emitter<SettingsState> emit,
  ) async {
    final result = await saveThemeMode(event.themeMode);
    result.fold(
      onSuccess: (_) {
        emit(
          SettingsLoaded(
            themeMode: event.themeMode,
            providers: state.providers,
            activeProvider: state.activeProvider,
            isTestingConnection: state.isTestingConnection,
            testConnectionResult: state.testConnectionResult,
            errorMessage: state.errorMessage,
          ),
        );
      },
      onFailure: (f) {
        emit(
          SettingsError(
            f.message,
            themeMode: state.themeMode,
            providers: state.providers,
            activeProvider: state.activeProvider,
            isTestingConnection: state.isTestingConnection,
            testConnectionResult: state.testConnectionResult,
          ),
        );
      },
    );
  }

  Future<void> _onSelectProvider(
    SelectProvider event,
    Emitter<SettingsState> emit,
  ) async {
    emit(
      SettingsLoading(
        themeMode: state.themeMode,
        providers: state.providers,
        activeProvider: state.activeProvider,
        isTestingConnection: state.isTestingConnection,
        testConnectionResult: state.testConnectionResult,
      ),
    );
    final result = await setActiveProvider(event.providerId);

    if (result.isFailure) {
      emit(
        SettingsError(
          result.failureValue?.message ?? 'Failed to set active provider',
          themeMode: state.themeMode,
          providers: state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    final providersResult = await getProviders();
    if (providersResult.isFailure) {
      emit(
        SettingsError(
          providersResult.failureValue?.message ?? 'Failed to reload providers',
          themeMode: state.themeMode,
          providers: state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    final activeProviderResult = await getActiveProvider();
    if (activeProviderResult.isFailure) {
      emit(
        SettingsError(
          activeProviderResult.failureValue?.message ??
              'Failed to reload active provider',
          themeMode: state.themeMode,
          providers: providersResult.successValue ?? state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    emit(
      SettingsLoaded(
        themeMode: state.themeMode,
        providers: providersResult.successValue ?? state.providers,
        activeProvider: activeProviderResult.successValue,
      ),
    );
  }

  Future<void> _onSaveProviderConfig(
    SaveProviderConfig event,
    Emitter<SettingsState> emit,
  ) async {
    emit(
      SettingsLoading(
        themeMode: state.themeMode,
        providers: state.providers,
        activeProvider: state.activeProvider,
        isTestingConnection: state.isTestingConnection,
        testConnectionResult: state.testConnectionResult,
      ),
    );
    final result = await saveProvider(event.provider);

    if (result.isFailure) {
      emit(
        SettingsError(
          result.failureValue?.message ?? 'Failed to save provider config',
          themeMode: state.themeMode,
          providers: state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    final providersResult = await getProviders();
    if (providersResult.isFailure) {
      emit(
        SettingsError(
          providersResult.failureValue?.message ?? 'Failed to reload providers',
          themeMode: state.themeMode,
          providers: state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    final activeProviderResult = await getActiveProvider();
    if (activeProviderResult.isFailure) {
      emit(
        SettingsError(
          activeProviderResult.failureValue?.message ??
              'Failed to reload active provider',
          themeMode: state.themeMode,
          providers: providersResult.successValue ?? state.providers,
          activeProvider: state.activeProvider,
          isTestingConnection: state.isTestingConnection,
          testConnectionResult: state.testConnectionResult,
        ),
      );
      return;
    }

    emit(
      SettingsLoaded(
        themeMode: state.themeMode,
        providers: providersResult.successValue ?? state.providers,
        activeProvider: activeProviderResult.successValue,
      ),
    );
  }

  Future<void> _onTestProvider(
    TestProvider event,
    Emitter<SettingsState> emit,
  ) async {
    emit(
      SettingsLoaded(
        themeMode: state.themeMode,
        providers: state.providers,
        activeProvider: state.activeProvider,
        isTestingConnection: true,
        testConnectionResult: null,
      ),
    );
    final result = await testProviderConnection(event.provider);

    result.fold(
      onSuccess: (success) {
        emit(
          SettingsLoaded(
            themeMode: state.themeMode,
            providers: state.providers,
            activeProvider: state.activeProvider,
            isTestingConnection: false,
            testConnectionResult: success,
          ),
        );
      },
      onFailure: (f) {
        emit(
          SettingsLoaded(
            themeMode: state.themeMode,
            providers: state.providers,
            activeProvider: state.activeProvider,
            isTestingConnection: false,
            testConnectionResult: false,
          ),
        );
      },
    );
  }

  void _onResetTestResult(ResetTestResult event, Emitter<SettingsState> emit) {
    emit(
      SettingsLoaded(
        themeMode: state.themeMode,
        providers: state.providers,
        activeProvider: state.activeProvider,
        isTestingConnection: false,
        testConnectionResult: null,
      ),
    );
  }
}
