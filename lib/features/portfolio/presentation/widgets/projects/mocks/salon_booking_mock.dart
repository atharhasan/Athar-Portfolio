import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/mocks/mock_loop.dart';
import 'package:flutter/material.dart';

/// Lookfindr: slots book up one by one across the salon's day, then the
/// confirmation stamps itself in.
class SalonBookingMock extends StatelessWidget {
  const SalonBookingMock({required this.accent, super.key});

  final Color accent;

  static const List<String> _days = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const List<String> _slots = <String>[
    '09:00',
    '10:30',
    '12:00',
    '13:30',
    '15:00',
    '16:30',
  ];

  @override
  Widget build(BuildContext context) {
    return MockLoop(
      duration: const Duration(seconds: 10),
      builder: (context, t) {
        final selectedDay = ((t * 7).floor() % 7).clamp(0, 6);
        final confirmProgress = stepProgress(t, 0.74, 0.10);

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: accent.withValues(alpha: 0.2),
                        ),
                        child: Icon(Icons.cut_rounded, size: 11, color: accent),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'Glow Studio',
                        style: AppTextStyles.mono(color: Colors.white, fontSize: 9, letterSpacing: 0),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.notifications_active_rounded,
                        size: 11,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (int index = 0; index < _days.length; index++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          width: 20,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: index == selectedDay
                                ? accent.withValues(alpha: 0.25)
                                : Colors.white.withValues(alpha: 0.04),
                            border: Border.all(
                              color: index == selectedDay
                                  ? accent
                                  : Colors.white.withValues(alpha: 0.06),
                            ),
                          ),
                          child: Text(
                            _days[index],
                            style: AppTextStyles.mono(
                              color: index == selectedDay
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.45),
                              fontSize: 8,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Available slots',
                    style: TextStyle(fontSize: 8, color: Colors.white.withValues(alpha: 0.5)),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                        childAspectRatio: 2.6,
                      ),
                      itemCount: _slots.length,
                      itemBuilder: (context, index) {
                        final booked = stepProgress(t, 0.12 + index * 0.08, 0.05);
                        return _SlotTile(
                          label: _slots[index],
                          booked: booked,
                          accent: accent,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (confirmProgress > 0)
              _ConfirmationOverlay(progress: confirmProgress, accent: accent),
          ],
        );
      },
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.label,
    required this.booked,
    required this.accent,
  });

  final String label;
  final double booked;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final isBooked = booked > 0.5;

    return Transform.scale(
      scale: 1 - 0.06 * (booked * (1 - booked) * 4),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isBooked
              ? accent.withValues(alpha: 0.20)
              : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color: isBooked ? accent.withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: AppTextStyles.mono(
                color: isBooked ? Colors.white : Colors.white.withValues(alpha: 0.55),
                fontSize: 8,
                letterSpacing: 0,
              ),
            ),
            if (isBooked) ...<Widget>[
              const SizedBox(width: 4),
              Icon(Icons.check_circle_rounded, size: 9, color: accent),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConfirmationOverlay extends StatelessWidget {
  const _ConfirmationOverlay({required this.progress, required this.accent});

  final double progress;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: progress.clamp(0, 1),
      child: ColoredBox(
        color: const Color(0xFF0B1020).withValues(alpha: 0.86),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: 54,
                child: CustomPaint(
                  painter: _CheckPainter(progress: progress, color: accent),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Booking confirmed',
                style: AppTextStyles.mono(color: Colors.white, fontSize: 9, letterSpacing: 0.4),
              ),
              const SizedBox(height: 4),
              Text(
                'Wed · 15:00 · Glow Studio',
                style: TextStyle(fontSize: 7.5, color: Colors.white.withValues(alpha: 0.55)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws the ring, then the tick, as progress advances.
class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 3;
    final ringProgress = (progress / 0.6).clamp(0.0, 1.0);
    final tickProgress = ((progress - 0.5) / 0.5).clamp(0.0, 1.0);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.57,
      6.28318 * ringProgress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..color = color,
    );

    if (tickProgress <= 0) return;

    final tick = Path()
      ..moveTo(center.dx - radius * 0.38, center.dy)
      ..lineTo(center.dx - radius * 0.08, center.dy + radius * 0.30)
      ..lineTo(center.dx + radius * 0.42, center.dy - radius * 0.28);

    final metrics = tick.computeMetrics().toList(growable: false);
    if (metrics.isEmpty) return;

    final metric = metrics.first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * tickProgress),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
