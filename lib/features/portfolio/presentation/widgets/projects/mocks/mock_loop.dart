import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:flutter/widgets.dart';

/// Drives a looping phone-mockup animation.
///
/// Centralises the controller lifecycle so each mock stays a pure function of
/// `t` (0 → 1). Under reduced motion the loop never starts and a single
/// representative frame is painted instead.
class MockLoop extends StatefulWidget {
  const MockLoop({
    required this.duration,
    required this.builder,
    this.staticFrame = 0.7,
    super.key,
  });

  final Duration duration;
  final Widget Function(BuildContext context, double t) builder;

  /// Frame shown when motion is reduced.
  final double staticFrame;

  @override
  State<MockLoop> createState() => _MockLoopState();
}

class _MockLoopState extends State<MockLoop> with SingleTickerProviderStateMixin {
  // Created eagerly: under reduced motion `build` never touches the
  // controller, and a lazy field would be initialised by `dispose` — during
  // unmount, when the element can no longer look up its TickerMode.
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MotionConfig.reducedOf(context)) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MotionConfig.reducedOf(context)) {
      return widget.builder(context, widget.staticFrame);
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => widget.builder(context, _controller.value),
      ),
    );
  }
}

/// Maps a global loop position to a local 0 → 1 progress for one step.
double stepProgress(double t, double start, double length) {
  if (length <= 0) return t >= start ? 1 : 0;
  return ((t - start) / length).clamp(0.0, 1.0);
}
