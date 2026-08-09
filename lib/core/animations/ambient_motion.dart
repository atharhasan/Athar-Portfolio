import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Slow vertical bob — the "floating" feel used by the hero avatar and the
/// floating glass badges. Skipped entirely under reduced motion.
class FloatBob extends StatelessWidget {
  const FloatBob({
    required this.child,
    this.distance = 8,
    this.duration = const Duration(milliseconds: 3200),
    this.delay = Duration.zero,
    super.key,
  });

  final Widget child;
  final double distance;
  final Duration duration;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    if (MotionConfig.reducedOf(context)) return child;

    return child
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(
          begin: -distance,
          end: distance,
          duration: duration,
          delay: delay,
          curve: Curves.easeInOut,
        );
  }
}

/// Breathing halo behind status dots and badges.
class PulseGlow extends StatelessWidget {
  const PulseGlow({
    required this.child,
    this.duration = const Duration(milliseconds: 1800),
    this.minOpacity = 0.35,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final double minOpacity;

  @override
  Widget build(BuildContext context) {
    if (MotionConfig.reducedOf(context)) return child;

    return child
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .fadeIn(begin: minOpacity, duration: duration, curve: Curves.easeInOut)
        .scaleXY(begin: 0.9, end: 1.15, duration: duration, curve: Curves.easeInOut);
  }
}
