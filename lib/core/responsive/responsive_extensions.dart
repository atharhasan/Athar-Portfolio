import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/breakpoints.dart';
import 'package:flutter/widgets.dart';

/// Responsive helpers used by every section, so breakpoint numbers live in one
/// place instead of being re-derived per widget.
extension ResponsiveX on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  ScreenSize get screen => Breakpoints.of(MediaQuery.sizeOf(this).width);

  bool get isMobile => screen == ScreenSize.mobile;

  bool get isTablet => screen == ScreenSize.tablet;

  /// True for desktop *and* wide — i.e. anything with a pointer-sized canvas.
  bool get isDesktop =>
      screen == ScreenSize.desktop || screen == ScreenSize.wide;

  bool get isWide => screen == ScreenSize.wide;

  /// Picks a value for the active breakpoint, falling back down the scale when
  /// a larger variant is not supplied.
  T responsive<T>({
    required T mobile,
    T? tablet,
    T? desktop,
    T? wide,
  }) {
    return switch (screen) {
      ScreenSize.mobile => mobile,
      ScreenSize.tablet => tablet ?? mobile,
      ScreenSize.desktop => desktop ?? tablet ?? mobile,
      ScreenSize.wide => wide ?? desktop ?? tablet ?? mobile,
    };
  }

  /// Horizontal page padding.
  double get pageGutter => responsive<double>(
        mobile: AppSpacing.lg,
        tablet: AppSpacing.xl,
        desktop: AppSpacing.xxl,
        wide: AppSpacing.huge,
      );

  /// Vertical rhythm between sections.
  double get sectionGap => responsive<double>(
        mobile: AppSpacing.sectionGapMobile,
        tablet: AppSpacing.sectionGapTablet,
        desktop: AppSpacing.sectionGapDesktop,
      );
}
