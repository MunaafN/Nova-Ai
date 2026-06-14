import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/constants.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SharedPreferences sharedPreferences;

  SettingsRepositoryImpl(this.sharedPreferences);

  @override
  Future<Result<ThemeMode, Failure>> getThemeMode() async {
    try {
      final themeStr = sharedPreferences.getString(AppConstants.keyThemeMode);
      if (themeStr == null) {
        return const Success(ThemeMode.system);
      }
      final themeMode = switch (themeStr) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      return Success(themeMode);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to load theme settings: $e'));
    }
  }

  @override
  Future<Result<void, Failure>> saveThemeMode(ThemeMode themeMode) async {
    try {
      final themeStr = switch (themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await sharedPreferences.setString(AppConstants.keyThemeMode, themeStr);
      return const Success(null);
    } catch (e) {
      return FailureResult(CacheFailure('Failed to save theme settings: $e'));
    }
  }
}
