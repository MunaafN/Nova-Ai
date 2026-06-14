import 'package:flutter/material.dart';
import '../../core/utils/result.dart';
import '../../core/errors/failures.dart';

abstract class SettingsRepository {
  Future<Result<ThemeMode, Failure>> getThemeMode();
  Future<Result<void, Failure>> saveThemeMode(ThemeMode themeMode);
}
