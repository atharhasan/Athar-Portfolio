/// Spacing and radius scale shared by every section.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double huge = 72;

  /// Vertical rhythm between page sections, per breakpoint.
  static const double sectionGapMobile = 72;
  static const double sectionGapTablet = 96;
  static const double sectionGapDesktop = 128;

  /// Content is never wider than this, regardless of window size.
  static const double maxContentWidth = 1200;

  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const double radiusXl = 32;
  static const double radiusPill = 999;

  static const double navBarHeight = 72;
}
