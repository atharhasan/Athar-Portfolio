import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Tilts its child in 3D toward the pointer and lifts it slightly on hover.
///
/// Pointer-only by design: on touch devices the child is returned untouched,
/// so no gesture is stolen from the scroll view underneath.
///
/// The pointer position is mapped against `context.size` rather than a
/// [LayoutBuilder]: a LayoutBuilder cannot answer intrinsic-size queries, and
/// these cards sit inside an [IntrinsicHeight] in the experience timeline.
class HoverTilt extends StatefulWidget {
  const HoverTilt({
    required this.child,
    this.maxTilt = 0.06,
    this.lift = 1.02,
    this.enabled = true,
    super.key,
  });

  final Widget child;

  /// Maximum rotation in radians on each axis.
  final double maxTilt;

  /// Scale applied while hovered.
  final double lift;
  final bool enabled;

  @override
  State<HoverTilt> createState() => _HoverTiltState();
}

class _HoverTiltState extends State<HoverTilt> {
  Offset _tilt = Offset.zero;
  bool _hovered = false;

  void _onHover(PointerHoverEvent event) {
    final size = context.size;
    if (size == null || size.isEmpty) return;

    // Map the pointer to [-1, 1] on both axes, centred on the widget.
    final dx = (event.localPosition.dx / size.width - 0.5) * 2;
    final dy = (event.localPosition.dy / size.height - 0.5) * 2;

    setState(() {
      _hovered = true;
      _tilt = Offset(dx.clamp(-1, 1), dy.clamp(-1, 1));
    });
  }

  void _reset() {
    if (!_hovered && _tilt == Offset.zero) return;
    setState(() {
      _hovered = false;
      _tilt = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || MotionConfig.reducedOf(context)) return widget.child;

    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => _reset(),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(begin: Offset.zero, end: _tilt),
        duration: AppDurations.fast,
        curve: Curves.easeOutCubic,
        builder: (context, tilt, child) {
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.0012) // perspective
            ..rotateX(-tilt.dy * widget.maxTilt)
            ..rotateY(tilt.dx * widget.maxTilt)
            ..scale(_hovered ? widget.lift : 1.0);
          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
