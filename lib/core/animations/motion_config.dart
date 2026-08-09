import 'package:flutter/widgets.dart';

/// Central switch for every animation in the app.
///
/// Two jobs:
/// 1. Honour the OS "reduce motion" accessibility setting.
/// 2. Let widget tests disable looping animations, which would otherwise make
///    `pumpAndSettle` hang forever.
class MotionConfig extends InheritedWidget {
  const MotionConfig({
    required this.reduced,
    required super.child,
    super.key,
  });

  /// When true: entrances resolve instantly and ambient loops paint a single
  /// static frame.
  final bool reduced;

  static MotionConfig? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionConfig>();

  /// Defaults to full motion when no [MotionConfig] is above in the tree.
  static bool reducedOf(BuildContext context) =>
      maybeOf(context)?.reduced ?? false;

  /// Collapses a duration to zero when motion is reduced.
  static Duration durationOf(BuildContext context, Duration duration) =>
      reducedOf(context) ? Duration.zero : duration;

  @override
  bool updateShouldNotify(MotionConfig oldWidget) => oldWidget.reduced != reduced;
}

/// Reads the platform accessibility settings and provides [MotionConfig].
///
/// Placed under `MaterialApp` so it sees the real `MediaQuery`.
class MotionScope extends StatelessWidget {
  const MotionScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    final reduced =
        (media?.disableAnimations ?? false) || (media?.accessibleNavigation ?? false);
    return MotionConfig(reduced: reduced, child: child);
  }
}
