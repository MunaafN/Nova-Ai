import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../domain/entities/ai_provider_entity.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {}

class UpdateThemeMode extends SettingsEvent {
  final ThemeMode themeMode;

  const UpdateThemeMode(this.themeMode);

  @override
  List<Object?> get props => [themeMode];
}

class SelectProvider extends SettingsEvent {
  final String providerId;

  const SelectProvider(this.providerId);

  @override
  List<Object?> get props => [providerId];
}

class SaveProviderConfig extends SettingsEvent {
  final AIProviderEntity provider;

  const SaveProviderConfig(this.provider);

  @override
  List<Object?> get props => [provider];
}

class TestProvider extends SettingsEvent {
  final AIProviderEntity provider;

  const TestProvider(this.provider);

  @override
  List<Object?> get props => [provider];
}

class ResetTestResult extends SettingsEvent {}
