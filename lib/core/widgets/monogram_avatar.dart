import 'dart:math' as math;

import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/widgets/gradient_text.dart';
import 'package:flutter/material.dart';

/// The hero mark: initials inside a conic-gradient ring with orbiting dots.
/// Drawn entirely in code — no image asset, crisp at any size.
class MonogramAvatar extends StatefulWidget {
  const MonogramAvatar({
    required this.initials,
    this.size = 220,
    super.key,
  });

  final String initials;
  final double size;

  @override
  State<MonogramAvatar> createState() => _MonogramAvatarState();
}

class _MonogramAvatarState extends State<MonogramAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.orbitLoop);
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
    final palette = context.palette;

    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _MonogramPainter(
                progress: _controller.value,
                colors: <Color>[palette.cyan, palette.violet, palette.magenta],
                trackColor: palette.glassBorder,
              ),
              child: child,
            );
          },
          child: Center(
            child: Container(
              width: widget.size * 0.62,
              height: widget.size * 0.62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.glassFill,
                border: Border.all(color: palette.glassBorder),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: palette.violet.withValues(alpha: 0.25),
                    blurRadius: 40,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: Center(
                child: GradientText(
                  widget.initials,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: widget.size * 0.24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonogramPainter extends CustomPainter {
  const _MonogramPainter({
    required this.progress,
    required this.colors,
    required this.trackColor,
  });

  final double progress;
  final List<Color> colors;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final angle = progress * 2 * math.pi;

    // Static track.
    canvas.drawCircle(
      center,
      radius - 6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = trackColor,
    );

    // Rotating conic ring.
    final ringRect = Rect.fromCircle(center: center, radius: radius - 6);
    canvas.drawArc(
      ringRect,
      angle,
      math.pi * 1.35,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: <Color>[...colors, colors.first],
          transform: GradientRotation(angle),
        ).createShader(ringRect),
    );

    // Counter-rotating dashed inner ring.
    final innerRect = Rect.fromCircle(center: center, radius: radius - 20);
    final dashPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = colors[1].withValues(alpha: 0.5);
    for (int i = 0; i < 24; i++) {
      final start = -angle * 0.6 + i * (2 * math.pi / 24);
      canvas.drawArc(innerRect, start, 0.06, false, dashPaint);
    }

    // Orbiting dots.
    for (int i = 0; i < 3; i++) {
      final dotAngle = angle + i * (2 * math.pi / 3);
      final orbitRadius = radius - 6;
      final offset = Offset(
        center.dx + math.cos(dotAngle) * orbitRadius,
        center.dy + math.sin(dotAngle) * orbitRadius,
      );
      final color = colors[i % colors.length];
      canvas
        ..drawCircle(offset, 9, Paint()..color = color.withValues(alpha: 0.18))
        ..drawCircle(offset, 4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_MonogramPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.trackColor != trackColor;
}
