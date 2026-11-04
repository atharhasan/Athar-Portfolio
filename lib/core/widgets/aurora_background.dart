import 'dart:math' as math;

import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The living canvas behind the whole page: a slow aurora of coloured light,
/// a parallax star field and a softly lit grid.
///
/// Performance notes:
/// * The blobs are plain gradient boxes moved by [Transform] inside
///   [RepaintBoundary]s — the gradient is rasterised once and only the
///   transform changes per frame.
/// * The star field is a single cheap [CustomPainter]; the grid never repaints.
/// * With reduced motion nothing animates: one static frame is painted.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({this.scrollOffset, super.key});

  /// Drives the parallax. Usually the page's scroll offset.
  final ValueListenable<double>? scrollOffset;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _starField;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.ambientLoop);
    _starField = _buildStarField();
  }

  List<_Star> _buildStarField() {
    // Fixed seed: the sky looks the same on every visit and in every test.
    final random = math.Random(20260807);
    return List<_Star>.generate(
      70,
      (index) => _Star(
        dx: random.nextDouble(),
        dy: random.nextDouble(),
        radius: 0.6 + random.nextDouble() * 1.6,
        depth: 0.2 + random.nextDouble() * 0.8,
        phase: random.nextDouble(),
      ),
      growable: false,
    );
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
    final scroll = widget.scrollOffset ?? const AlwaysStoppedAnimation<double>(0);

    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: palette.canvasGradient),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final blobSize = math.max(size.shortestSide * 0.95, 360.0);

            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                _AuroraBlob(
                  animation: _controller,
                  scroll: scroll,
                  color: palette.auroraCyan,
                  size: blobSize,
                  origin: const Alignment(-0.75, -0.85),
                  travel: const Offset(90, 60),
                  parallax: 0.18,
                  phase: 0,
                ),
                _AuroraBlob(
                  animation: _controller,
                  scroll: scroll,
                  color: palette.auroraViolet,
                  size: blobSize * 1.15,
                  origin: const Alignment(0.85, -0.35),
                  travel: const Offset(-70, 110),
                  parallax: 0.1,
                  phase: 0.33,
                ),
                _AuroraBlob(
                  animation: _controller,
                  scroll: scroll,
                  color: palette.auroraMagenta,
                  size: blobSize * 0.9,
                  origin: const Alignment(-0.1, 0.9),
                  travel: const Offset(120, -80),
                  parallax: 0.26,
                  phase: 0.66,
                ),
                RepaintBoundary(
                  child: CustomPaint(
                    painter: _GridPainter(
                      verticalColor: palette.cyan.withValues(
                        alpha: context.isDarkMode ? 0.14 : 0.08,
                      ),
                      horizontalColor: palette.violet.withValues(
                        alpha: context.isDarkMode ? 0.12 : 0.07,
                      ),
                    ),
                  ),
                ),
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: Listenable.merge(<Listenable>[_controller, scroll]),
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _StarFieldPainter(
                          stars: _starField,
                          color: palette.starField,
                          time: _controller.value,
                          scrollOffset: scroll.value,
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AuroraBlob extends StatelessWidget {
  const _AuroraBlob({
    required this.animation,
    required this.scroll,
    required this.color,
    required this.size,
    required this.origin,
    required this.travel,
    required this.parallax,
    required this.phase,
  });

  final Animation<double> animation;
  final ValueListenable<double> scroll;
  final Color color;
  final double size;
  final Alignment origin;
  final Offset travel;
  final double parallax;
  final double phase;

  @override
  Widget build(BuildContext context) {
    final blob = RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[color, color.withValues(alpha: 0), ],
              stops: const <double>[0, 1],
            ),
          ),
        ),
      ),
    );

    return Align(
      alignment: origin,
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[animation, scroll]),
        builder: (context, child) {
          final t = (animation.value + phase) * 2 * math.pi;
          final drift = Offset(
            math.sin(t) * travel.dx,
            math.cos(t * 0.8) * travel.dy,
          );
          return Transform.translate(
            offset: drift + Offset(0, -scroll.value * parallax),
            child: child,
          );
        },
        child: blob,
      ),
    );
  }
}

@immutable
class _Star {
  const _Star({
    required this.dx,
    required this.dy,
    required this.radius,
    required this.depth,
    required this.phase,
  });

  final double dx;
  final double dy;
  final double radius;

  /// 0 = far away (barely moves), 1 = close (moves most).
  final double depth;
  final double phase;
}

class _StarFieldPainter extends CustomPainter {
  const _StarFieldPainter({
    required this.stars,
    required this.color,
    required this.time,
    required this.scrollOffset,
  });

  final List<_Star> stars;
  final Color color;
  final double time;
  final double scrollOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final star in stars) {
      final parallax = scrollOffset * star.depth * 0.25;
      final y = (star.dy * size.height - parallax) % size.height;
      final twinkle = 0.45 + 0.55 * (0.5 + 0.5 * math.sin((time + star.phase) * 2 * math.pi));

      paint.color = color.withValues(alpha: color.a * twinkle);
      canvas.drawCircle(
        Offset(star.dx * size.width, y),
        star.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarFieldPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.scrollOffset != scrollOffset ||
      oldDelegate.color != color;
}

class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.verticalColor,
    required this.horizontalColor,
  });

  final Color verticalColor;
  final Color horizontalColor;

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 72.0;
    final glow = Paint()..strokeWidth = 6;
    final line = Paint()..strokeWidth = 1;

    glow.color = verticalColor.withValues(alpha: verticalColor.a * 0.25);
    line.color = verticalColor;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), glow);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }

    glow.color = horizontalColor.withValues(alpha: horizontalColor.a * 0.25);
    line.color = horizontalColor;
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), glow);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.verticalColor != verticalColor ||
      oldDelegate.horizontalColor != horizontalColor;
}
