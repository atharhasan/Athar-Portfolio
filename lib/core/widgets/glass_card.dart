import 'dart:ui' as ui;

import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Frosted panel used for every card on the page.
///
/// [blur] is opt-in: a real [BackdropFilter] is expensive, especially on web
/// with many cards on screen, so by default the glass is faked with a
/// translucent fill over the aurora — visually near-identical, far cheaper.
/// Reserve `blur: true` for the few surfaces that sit above scrolling content
/// (nav bar, modal sheets).
class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppSpacing.radiusLg,
    this.blur = false,
    this.strong = false,
    this.accent,
    this.borderWidth = 1,
    this.margin,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;

  /// Uses the more opaque fill — for content that needs extra legibility.
  final bool strong;

  /// Tints the border and adds a soft glow of this colour.
  final Color? accent;
  final double borderWidth;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final borderRadius = BorderRadius.circular(radius);
    final borderColor = accent?.withValues(alpha: 0.45) ?? palette.glassBorder;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(color: borderColor, width: borderWidth),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            strong ? palette.glassFillStrong : palette.glassFill,
            palette.glassHighlight,
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: accent?.withValues(alpha: 0.16) ?? palette.shadow,
            blurRadius: accent != null ? 32 : 24,
            spreadRadius: accent != null ? -6 : -10,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );

    if (blur) {
      content = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: content,
        ),
      );
    }

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: content,
    );
  }
}
