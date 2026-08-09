import 'package:athar_portfolio/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Every colour the portfolio paints with, resolved for one brightness.
///
/// Registered as a [ThemeExtension] so widgets read `context.palette` and stay
/// correct when the theme toggles — no `Theme.of(context).brightness` checks
/// scattered through the widget tree.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvasTop,
    required this.canvasBottom,
    required this.surface,
    required this.glassFill,
    required this.glassFillStrong,
    required this.glassBorder,
    required this.glassHighlight,
    required this.cyan,
    required this.violet,
    required this.magenta,
    required this.mint,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.shadow,
    required this.auroraCyan,
    required this.auroraViolet,
    required this.auroraMagenta,
    required this.starField,
  });

  factory AppPalette.dark() => const AppPalette(
        canvasTop: AppColors.nightTop,
        canvasBottom: AppColors.nightBottom,
        surface: AppColors.nightSurface,
        glassFill: Color(0x14FFFFFF),
        glassFillStrong: Color(0x1FFFFFFF),
        glassBorder: Color(0x1FFFFFFF),
        glassHighlight: Color(0x0DFFFFFF),
        cyan: AppColors.cyan,
        violet: AppColors.violet,
        magenta: AppColors.magenta,
        mint: AppColors.mint,
        textPrimary: AppColors.nightTextPrimary,
        textSecondary: AppColors.nightTextSecondary,
        textMuted: AppColors.nightTextMuted,
        shadow: Color(0x66000000),
        auroraCyan: Color(0x5522D3EE),
        auroraViolet: Color(0x558B5CF6),
        auroraMagenta: Color(0x33F472B6),
        starField: Color(0x40FFFFFF),
      );

  factory AppPalette.light() => const AppPalette(
        canvasTop: AppColors.dayTop,
        canvasBottom: AppColors.dayBottom,
        surface: AppColors.daySurface,
        glassFill: Color(0xB3FFFFFF),
        glassFillStrong: Color(0xE6FFFFFF),
        glassBorder: Color(0x140B1020),
        glassHighlight: Color(0x0A0B1020),
        cyan: AppColors.cyanDeep,
        violet: AppColors.violetDeep,
        magenta: AppColors.magentaDeep,
        mint: AppColors.mintDeep,
        textPrimary: AppColors.dayTextPrimary,
        textSecondary: AppColors.dayTextSecondary,
        textMuted: AppColors.dayTextMuted,
        shadow: Color(0x1A0B1020),
        auroraCyan: Color(0x3322D3EE),
        auroraViolet: Color(0x338B5CF6),
        auroraMagenta: Color(0x22F472B6),
        starField: Color(0x140B1020),
      );

  final Color canvasTop;
  final Color canvasBottom;
  final Color surface;
  final Color glassFill;
  final Color glassFillStrong;
  final Color glassBorder;
  final Color glassHighlight;
  final Color cyan;
  final Color violet;
  final Color magenta;
  final Color mint;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color shadow;
  final Color auroraCyan;
  final Color auroraViolet;
  final Color auroraMagenta;
  final Color starField;

  /// The signature cyan → violet → magenta sweep used by buttons, borders and
  /// gradient text.
  LinearGradient get brandGradient => LinearGradient(
        colors: <Color>[cyan, violet, magenta],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  LinearGradient get canvasGradient => LinearGradient(
        colors: <Color>[canvasTop, canvasBottom],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  @override
  AppPalette copyWith({
    Color? canvasTop,
    Color? canvasBottom,
    Color? surface,
    Color? glassFill,
    Color? glassFillStrong,
    Color? glassBorder,
    Color? glassHighlight,
    Color? cyan,
    Color? violet,
    Color? magenta,
    Color? mint,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? shadow,
    Color? auroraCyan,
    Color? auroraViolet,
    Color? auroraMagenta,
    Color? starField,
  }) {
    return AppPalette(
      canvasTop: canvasTop ?? this.canvasTop,
      canvasBottom: canvasBottom ?? this.canvasBottom,
      surface: surface ?? this.surface,
      glassFill: glassFill ?? this.glassFill,
      glassFillStrong: glassFillStrong ?? this.glassFillStrong,
      glassBorder: glassBorder ?? this.glassBorder,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      cyan: cyan ?? this.cyan,
      violet: violet ?? this.violet,
      magenta: magenta ?? this.magenta,
      mint: mint ?? this.mint,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      shadow: shadow ?? this.shadow,
      auroraCyan: auroraCyan ?? this.auroraCyan,
      auroraViolet: auroraViolet ?? this.auroraViolet,
      auroraMagenta: auroraMagenta ?? this.auroraMagenta,
      starField: starField ?? this.starField,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      canvasTop: mix(canvasTop, other.canvasTop),
      canvasBottom: mix(canvasBottom, other.canvasBottom),
      surface: mix(surface, other.surface),
      glassFill: mix(glassFill, other.glassFill),
      glassFillStrong: mix(glassFillStrong, other.glassFillStrong),
      glassBorder: mix(glassBorder, other.glassBorder),
      glassHighlight: mix(glassHighlight, other.glassHighlight),
      cyan: mix(cyan, other.cyan),
      violet: mix(violet, other.violet),
      magenta: mix(magenta, other.magenta),
      mint: mix(mint, other.mint),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textMuted: mix(textMuted, other.textMuted),
      shadow: mix(shadow, other.shadow),
      auroraCyan: mix(auroraCyan, other.auroraCyan),
      auroraViolet: mix(auroraViolet, other.auroraViolet),
      auroraMagenta: mix(auroraMagenta, other.auroraMagenta),
      starField: mix(starField, other.starField),
    );
  }
}

extension PaletteX on BuildContext {
  /// Shorthand for the active [AppPalette].
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.dark();

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
