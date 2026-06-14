import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../domain/entities/ai_provider_entity.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final List<AIProviderEntity> providers;
  final AIProviderEntity? activeProvider;
  final bool isLoading;
  final bool isTestingConnection;
  final bool?
  testConnectionResult; // null = untested, true = success, false = fail
  final String? errorMessage;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.providers = const [],
    this.activeProvider,
    this.isLoading = false,
    this.isTestingConnection = false,
    this.testConnectionResult,
    this.errorMessage,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    List<AIProviderEntity>? providers,
    AIProviderEntity? activeProvider,
    bool? isLoading,
    bool? isTestingConnection,
    bool? testConnectionResult,
    String? errorMessage,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      providers: providers ?? this.providers,
      activeProvider: activeProvider ?? this.activeProvider,
      isLoading: isLoading ?? this.isLoading,
      isTestingConnection: isTestingConnection ?? this.isTestingConnection,
      testConnectionResult: testConnectionResult ?? this.testConnectionResult,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  // Helper method to update result while preserving other fields
  SettingsState withTestResult(bool? result, {bool isTesting = false}) {
    return SettingsState(
      themeMode: themeMode,
      providers: providers,
      activeProvider: activeProvider,
      isLoading: isLoading,
      isTestingConnection: isTesting,
      testConnectionResult: result,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    themeMode,
    providers,
    activeProvider,
    isLoading,
    isTestingConnection,
    testConnectionResult,
    errorMessage,
  ];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial() : super();
}

class SettingsLoading extends SettingsState {
  const SettingsLoading({
    super.themeMode = ThemeMode.system,
    super.providers = const [],
    super.activeProvider,
    super.isTestingConnection = false,
    super.testConnectionResult,
    super.errorMessage,
  }) : super(isLoading: true);
}

class SettingsLoaded extends SettingsState {
  const SettingsLoaded({
    required super.themeMode,
    required super.providers,
    super.activeProvider,
    super.isLoading = false,
    super.isTestingConnection = false,
    super.testConnectionResult,
    super.errorMessage,
  });
}

class SettingsError extends SettingsState {
  const SettingsError(
    String message, {
    super.themeMode = ThemeMode.system,
    super.providers = const [],
    super.activeProvider,
    super.isLoading = false,
    super.isTestingConnection = false,
    super.testConnectionResult,
  }) : super(errorMessage: message);
}
