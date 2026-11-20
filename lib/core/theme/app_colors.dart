import 'package:flutter/material.dart';

/// Raw palette values. Widgets should read colours from `context.palette`
/// (see `app_palette.dart`) so they stay correct in both brightness modes —
/// these constants exist only to build those palettes.
abstract final class AppColors {
  // Soft lavender accents. Keep the legacy field names so existing widgets
  // can share the new identity without coupling presentation to raw colours.
  static const Color cyan = Color(0xFFC7B4F4);
  static const Color violet = Color(0xFFA98CDE);
  static const Color magenta = Color(0xFFE0CFF8);
  static const Color mint = Color(0xFFA7D8B8);

  // Darker accent variants for readable contrast on light backgrounds.
  static const Color cyanDeep = Color(0xFF69459F);
  static const Color violetDeep = Color(0xFF5C3C91);
  static const Color magentaDeep = Color(0xFF7653A0);
  static const Color mintDeep = Color(0xFF38704C);

  // Dark canvas.
  static const Color nightTop = Color(0xFF171421);
  static const Color nightBottom = Color(0xFF211B2D);
  static const Color nightSurface = Color(0xFF292239);
  static const Color nightTextPrimary = Color(0xFFF7F3FF);
  static const Color nightTextSecondary = Color(0xFFD0C7E0);
  static const Color nightTextMuted = Color(0xFFAB9FBE);

  // Light canvas.
  static const Color dayTop = Color(0xFFF9F7FD);
  static const Color dayBottom = Color(0xFFF0EBF8);
  static const Color daySurface = Color(0xFFFFFDFF);
  static const Color dayTextPrimary = Color(0xFF2B2238);
  static const Color dayTextSecondary = Color(0xFF5F536F);
  static const Color dayTextMuted = Color(0xFF6F627F);
}
