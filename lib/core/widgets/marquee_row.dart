import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:flutter/widgets.dart';

/// Infinite horizontal ticker. Renders two copies of [children] and slides by
/// exactly one copy's width, so the seam is invisible. Pauses while hovered.
class MarqueeRow extends StatefulWidget {
  const MarqueeRow({
    required this.children,
    this.spacing = 12,
    this.height = 34,
    this.duration = AppDurations.marqueeLoop,
    this.reverse = false,
    super.key,
  });

  final List<Widget> children;
  final double spacing;

  /// Fixed track height — the row lives inside an [OverflowBox], which needs a
  /// bounded height to lay out against unbounded width.
  final double height;
  final Duration duration;

  /// Slides right-to-left by default; `true` runs the other way.
  final bool reverse;

  @override
  State<MarqueeRow> createState() => _MarqueeRowState();
}

class _MarqueeRowState extends State<MarqueeRow>
    with SingleTickerProviderStateMixin {
  final GlobalKey _copyKey = GlobalKey();
  late final AnimationController _controller;

  double _copyWidth = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final box = _copyKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    setState(() => _copyWidth = box.size.width);
    if (!_started && !MotionConfig.reducedOf(context)) {
      _started = true;
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _copy({Key? key}) => Row(
        key: key,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final child in widget.children) ...<Widget>[
            child,
            SizedBox(width: widget.spacing),
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          maxWidth: double.infinity,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final travel = _copyWidth * _controller.value;
              return Transform.translate(
                offset: Offset(widget.reverse ? travel - _copyWidth : -travel, 0),
                child: child,
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _copy(key: _copyKey),
                _copy(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
