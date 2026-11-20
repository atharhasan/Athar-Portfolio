import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/utils/frame_scheduling.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Reports when its subtree scrolls into the viewport.
///
/// One detector implementation for the whole app: [RevealOnScroll],
/// [AnimatedCounter] and the section mockups all build on it instead of each
/// re-inventing visibility math.
///
/// The widget's trigger point is measured **once**, after layout, as a scroll
/// offset. Every later scroll notification is then a numeric comparison. That
/// matters: a long page carries dozens of these, scroll positions notify from
/// inside layout, and doing render-geometry work there per widget makes frames
/// re-enter layout until they never finish. The listener also detaches after
/// the first reveal, so a fully scrolled page has none left.
class ScrollReveal extends StatefulWidget {
  const ScrollReveal({
    required this.builder,
    this.triggerFraction = 0.88,
    this.keepAliveOnce = true,
    super.key,
  });

  final Widget Function(BuildContext context, bool revealed) builder;

  /// Reveal once the widget's top edge is above this fraction of the viewport.
  final double triggerFraction;

  /// When false, the widget re-hides after scrolling back out of view.
  final bool keepAliveOnce;

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal> {
  bool _revealed = false;
  ScrollPosition? _position;

  /// Scroll offset at which this widget becomes visible.
  double? _revealAt;

  /// Scroll offset past which it has left the viewport again. Only consulted
  /// when the caller wants re-hiding (`keepAliveOnce: false`).
  double? _hideAfter;
  double _measuredViewport = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _attach());
  }

  void _attach() {
    if (!mounted) return;

    // Reduced motion (or a test): show everything, never listen to scrolls.
    if (MotionConfig.reducedOf(context)) {
      _reveal();
      return;
    }

    final position = Scrollable.maybeOf(context)?.position;
    if (position == null) {
      // Not inside a scroll view — nothing to wait for.
      _reveal();
      return;
    }

    _position = position..addListener(_onScroll);
    _measure();
    _evaluate();
  }

  /// Converts the widget's layout position into a scroll-offset threshold.
  void _measure() {
    final position = _position;
    if (position == null || !position.hasViewportDimension) return;

    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;

    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) {
      _reveal();
      return;
    }

    _measuredViewport = position.viewportDimension;

    final topOffset = viewport.getOffsetToReveal(box, 0).offset;
    _revealAt = topOffset - _measuredViewport * widget.triggerFraction;
    _hideAfter = topOffset + box.size.height;
  }

  void _onScroll() {
    final position = _position;
    if (position == null) return;

    // A resized window invalidates the measured threshold.
    if (position.viewportDimension != _measuredViewport) {
      whenFrameIsSafe(() {
        if (!mounted) return;
        _measure();
        _evaluate();
      });
      return;
    }

    _evaluate();
  }

  void _evaluate() {
    final position = _position;
    final revealAt = _revealAt;
    if (!mounted || position == null || revealAt == null) return;

    // Widgets that stay revealed only need the entry threshold; the ones that
    // re-hide (the projects carousel pauses its tickers) also need to know
    // when they have scrolled off the top.
    final hideAfter = _hideAfter;
    final visible = position.pixels >= revealAt &&
        (widget.keepAliveOnce || hideAfter == null || position.pixels <= hideAfter);

    if (visible && !_revealed) {
      whenFrameIsSafe(() {
        if (!mounted) return;
        _reveal();
        if (widget.keepAliveOnce) _detach();
      });
    } else if (!visible && _revealed && !widget.keepAliveOnce) {
      whenFrameIsSafe(() {
        if (mounted && _revealed) setState(() => _revealed = false);
      });
    }
  }

  void _reveal() {
    if (_revealed || !mounted) return;
    setState(() => _revealed = true);
  }

  void _detach() {
    _position?.removeListener(_onScroll);
    _position = null;
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _revealed);
}

/// Fades and lifts its child into place the first time it enters the viewport.
class RevealOnScroll extends StatelessWidget {
  const RevealOnScroll({
    required this.child,
    this.delay = Duration.zero,
    this.offsetY = 0.16,
    this.offsetX = 0,
    this.scaleFrom,
    this.duration = AppDurations.reveal,
    super.key,
  });

  final Widget child;
  final Duration delay;

  /// Slide distance as a fraction of the child's own height / width.
  final double offsetY;
  final double offsetX;

  /// Optional scale-in start value (e.g. `0.92`).
  final double? scaleFrom;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final reduced = MotionConfig.reducedOf(context);
    if (reduced) return child;

    return ScrollReveal(
      builder: (context, revealed) {
        Animate animation = child
            .animate(target: revealed ? 1 : 0)
            .fadeIn(duration: duration, delay: delay, curve: Curves.easeOutCubic);

        if (offsetY != 0 || offsetX != 0) {
          animation = animation.slide(
            begin: Offset(offsetX, offsetY),
            end: Offset.zero,
            duration: duration,
            delay: delay,
            curve: Curves.easeOutCubic,
          );
        }
        if (scaleFrom != null) {
          animation = animation.scaleXY(
            begin: scaleFrom!,
            end: 1,
            duration: duration,
            delay: delay,
            curve: Curves.easeOutBack,
          );
        }
        return animation;
      },
    );
  }
}

/// Staggers [RevealOnScroll] across a list of children.
List<Widget> staggerReveal(
  List<Widget> children, {
  Duration step = AppDurations.stagger,
  double offsetY = 0.16,
  double? scaleFrom,
}) {
  return List<Widget>.generate(
    children.length,
    (index) => RevealOnScroll(
      delay: step * index,
      offsetY: offsetY,
      scaleFrom: scaleFrom,
      child: children[index],
    ),
    growable: false,
  );
}
