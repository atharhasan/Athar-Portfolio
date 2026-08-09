import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:flutter/material.dart';

/// Maps the Flutter-free domain enum onto Material's [ThemeMode].
extension AppThemeModeX on AppThemeMode {
  ThemeMode get materialMode => switch (this) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };
}
