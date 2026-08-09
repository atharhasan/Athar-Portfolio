/// Layout breakpoints, in logical pixels.
enum ScreenSize { mobile, tablet, desktop, wide }

abstract final class Breakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
  static const double wide = 1440;

  static ScreenSize of(double width) {
    if (width >= wide) return ScreenSize.wide;
    if (width >= desktop) return ScreenSize.desktop;
    if (width >= tablet) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }
}
