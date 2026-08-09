import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData dark() => _build(AppPalette.dark(), Brightness.dark);

  static ThemeData light() => _build(AppPalette.light(), Brightness.light);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final textTheme = AppTextStyles.textTheme(
      primary: palette.textPrimary,
      secondary: palette.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.canvasTop,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.violet,
        brightness: brightness,
      ).copyWith(
        primary: palette.cyan,
        secondary: palette.violet,
        tertiary: palette.magenta,
        surface: palette.surface,
        onSurface: palette.textPrimary,
      ),
      dividerTheme: DividerThemeData(color: palette.glassBorder, thickness: 1),
      iconTheme: IconThemeData(color: palette.textSecondary),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: palette.glassBorder),
        ),
        textStyle: textTheme.bodySmall,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.glassBorder),
        ),
      ),
      // The aurora canvas is painted behind everything, so Material surfaces
      // must not paint their own opaque background.
      canvasColor: Colors.transparent,
      splashFactory: InkRipple.splashFactory,
    );
  }
}
