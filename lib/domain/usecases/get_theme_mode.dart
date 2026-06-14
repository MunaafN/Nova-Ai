import 'package:flutter/material.dart';
import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';
import '../repositories/settings_repository.dart';

class GetThemeMode {
  final SettingsRepository repository;

  GetThemeMode(this.repository);

  Future<Result<ThemeMode, Failure>> call() {
    return repository.getThemeMode();
  }
}
