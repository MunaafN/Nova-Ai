import 'package:flutter/material.dart';
import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../repositories/settings_repository.dart';

class SaveThemeMode {
  final SettingsRepository repository;

  SaveThemeMode(this.repository);

  Future<Result<void, Failure>> call(ThemeMode themeMode) {
    return repository.saveThemeMode(themeMode);
  }
}
