import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:flutter/widgets.dart';

/// Counts up from zero to [value] the first time it scrolls into view.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration = AppDurations.counter,
    super.key,
  });

  final int value;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final reduced = MotionConfig.reducedOf(context);

    return ScrollReveal(
      builder: (context, revealed) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: revealed ? value.toDouble() : 0),
          duration: reduced ? Duration.zero : duration,
          curve: Curves.easeOutExpo,
          builder: (context, animated, _) {
            return Text(
              '$prefix${animated.round()}$suffix',
              style: style,
              // The digit count changes while counting; keep the baseline stable.
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
              ),
            );
          },
        );
      },
    );
  }
}
