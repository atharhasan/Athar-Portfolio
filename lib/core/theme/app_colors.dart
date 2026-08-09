import 'package:flutter/material.dart';

/// Raw palette values. Widgets should read colours from `context.palette`
/// (see `app_palette.dart`) so they stay correct in both brightness modes —
/// these constants exist only to build those palettes.
abstract final class AppColors {
  // Shared accents — the aurora identity.
  static const Color cyan = Color(0xFF22D3EE);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color magenta = Color(0xFFF472B6);
  static const Color mint = Color(0xFF34D399);

  // Darker accent variants, used on light backgrounds where the neon versions
  // fail contrast checks.
  static const Color cyanDeep = Color(0xFF0891B2);
  static const Color violetDeep = Color(0xFF6D28D9);
  static const Color magentaDeep = Color(0xFFDB2777);
  static const Color mintDeep = Color(0xFF059669);

  // Dark canvas.
  static const Color nightTop = Color(0xFF05070F);
  static const Color nightBottom = Color(0xFF0A0F20);
  static const Color nightSurface = Color(0xFF0D1327);
  static const Color nightTextPrimary = Color(0xFFEAF0FF);
  static const Color nightTextSecondary = Color(0xFFA7B0C9);
  static const Color nightTextMuted = Color(0xFF6C7793);

  // Light canvas.
  static const Color dayTop = Color(0xFFF7F8FD);
  static const Color dayBottom = Color(0xFFEDF1FB);
  static const Color daySurface = Color(0xFFFFFFFF);
  static const Color dayTextPrimary = Color(0xFF0B1020);
  static const Color dayTextSecondary = Color(0xFF47506B);
  // Darkened from #7C879E so muted labels clear WCAG AA (4.5:1) on the light
  // canvas — they carry real content (periods, section eyebrows, hints).
  static const Color dayTextMuted = Color(0xFF67718A);
}
