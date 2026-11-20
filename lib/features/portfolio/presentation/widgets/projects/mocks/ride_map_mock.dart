import 'dart:math' as math;

import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/mock_loop.dart';
import 'package:flutter/material.dart';

/// Ride Unity: the route draws itself, the car drives it, the ETA ticks down.
class RideMapMock extends StatelessWidget {
  const RideMapMock({required this.accent, super.key});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return MockLoop(
      duration: const Duration(seconds: 12),
      builder: (context, t) {
        final routeProgress = stepProgress(t, 0.05, 0.30);
        final driveProgress = stepProgress(t, 0.18, 0.62);
        final minutesLeft = (9 * (1 - driveProgress)).ceil().clamp(1, 9);

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              painter: _MapPainter(
                accent: accent,
                routeProgress: routeProgress,
                driveProgress: driveProgress,
                pulse: t,
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _EtaPill(minutes: minutesLeft, accent: accent),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _DriverCard(
                progress: stepProgress(t, 0.10, 0.08),
                driveProgress: driveProgress,
                accent: accent,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EtaPill extends StatelessWidget {
  const _EtaPill({required this.minutes, required this.accent});

  final int minutes;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF11172B).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.schedule_rounded, size: 10, color: accent),
          const SizedBox(width: 5),
          Text(
            '$minutes min · 2.4 km',
            style: AppTextStyles.mono(color: Colors.white, fontSize: 8, letterSpacing: 0),
          ),
        ],
      ),
    );
  }
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({
    required this.progress,
    required this.driveProgress,
    required this.accent,
  });

  final double progress;
  final double driveProgress;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return const SizedBox.shrink();
    final arrived = driveProgress >= 1;

    return Transform.translate(
      offset: Offset(0, 70 * (1 - Curves.easeOutCubic.transform(progress))),
      child: Container(
        margin: const EdgeInsets.all(9),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: const Color(0xFF11172B).withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.2),
                    border: Border.all(color: accent.withValues(alpha: 0.6)),
                  ),
                  child: Icon(Icons.person_rounded, size: 13, color: accent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        arrived ? 'Driver arrived' : 'Omar · Toyota Corolla',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mono(
                          color: Colors.white,
                          fontSize: 8,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: <Widget>[
                          const Icon(Icons.star_rounded, size: 9, color: Color(0xFFF5C451)),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              '4.9 · RUN 2841',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 7.5,
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Icon(Icons.chat_bubble_rounded, size: 10, color: accent),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: driveProgress,
                minHeight: 3,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.accent,
    required this.routeProgress,
    required this.driveProgress,
    required this.pulse,
  });

  final Color accent;
  final double routeProgress;
  final double driveProgress;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    _paintCity(canvas, size);

    final route = _buildRoute(size);
    final metrics = route.computeMetrics().toList(growable: false);
    if (metrics.isEmpty) return;
    final metric = metrics.first;

    // Faded full route, then the drawn-in portion on top.
    canvas.drawPath(
      route,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.08),
    );

    if (routeProgress > 0) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * routeProgress),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: <Color>[accent, accent.withValues(alpha: 0.55)],
          ).createShader(Offset.zero & size),
      );
    }

    final pickup = metric.getTangentForOffset(0)?.position;
    final dropoff = metric.getTangentForOffset(metric.length)?.position;

    if (pickup != null) _paintPin(canvas, pickup, accent, filled: true);
    if (dropoff != null) _paintPin(canvas, dropoff, Colors.white, filled: false);

    if (driveProgress > 0) {
      final tangent = metric.getTangentForOffset(metric.length * driveProgress);
      if (tangent != null) {
        _paintCar(canvas, tangent.position, tangent.angle);
      }
    }
  }

  /// Faint blocks and roads so the route has a city to drive through.
  void _paintCity(Canvas canvas, Size size) {
    final blockPaint = Paint()..color = Colors.white.withValues(alpha: 0.035);
    final roadPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = Colors.white.withValues(alpha: 0.045);

    for (double y = size.height * 0.12; y < size.height; y += size.height * 0.22) {
      canvas.drawLine(Offset(-10, y), Offset(size.width + 10, y + 8), roadPaint);
    }
    for (double x = size.width * 0.18; x < size.width; x += size.width * 0.3) {
      canvas.drawLine(Offset(x, -10), Offset(x + 10, size.height + 10), roadPaint);
    }

    final random = math.Random(7);
    for (int i = 0; i < 14; i++) {
      final left = random.nextDouble() * size.width * 0.85;
      final top = random.nextDouble() * size.height * 0.85;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, 16 + random.nextDouble() * 26, 14 + random.nextDouble() * 22),
          const Radius.circular(3),
        ),
        blockPaint,
      );
    }
  }

  Path _buildRoute(Size size) {
    return Path()
      ..moveTo(size.width * 0.16, size.height * 0.78)
      ..cubicTo(
        size.width * 0.10,
        size.height * 0.55,
        size.width * 0.55,
        size.height * 0.62,
        size.width * 0.52,
        size.height * 0.44,
      )
      ..cubicTo(
        size.width * 0.50,
        size.height * 0.30,
        size.width * 0.74,
        size.height * 0.34,
        size.width * 0.80,
        size.height * 0.20,
      );
  }

  void _paintPin(Canvas canvas, Offset center, Color color, {required bool filled}) {
    final halo = 5 + 3 * math.sin(pulse * 6 * math.pi).abs();
    canvas
      ..drawCircle(center, halo + 3, Paint()..color = color.withValues(alpha: 0.15))
      ..drawCircle(center, 4.5, Paint()..color = filled ? color : const Color(0xFF0B1020))
      ..drawCircle(
        center,
        4.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = color,
      );
  }

  void _paintCar(Canvas canvas, Offset position, double angle) {
    canvas
      ..save()
      ..translate(position.dx, position.dy)
      ..rotate(angle);

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-9, -5.5, 18, 11),
      const Radius.circular(3.5),
    );
    canvas
      ..drawRRect(body, Paint()..color = Colors.white)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-3, -4, 7, 8),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF0B1020).withValues(alpha: 0.7),
      )
      // Headlight cone.
      ..drawPath(
        Path()
          ..moveTo(9, -4)
          ..lineTo(24, -10)
          ..lineTo(24, 10)
          ..lineTo(9, 4)
          ..close(),
        Paint()..color = const Color(0xFFFFF0B3).withValues(alpha: 0.10),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_MapPainter oldDelegate) =>
      oldDelegate.routeProgress != routeProgress ||
      oldDelegate.driveProgress != driveProgress ||
      oldDelegate.pulse != pulse ||
      oldDelegate.accent != accent;
}
