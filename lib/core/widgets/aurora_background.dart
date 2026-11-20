import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A quiet canvas that lets the content carry the visual weight.
/// The scroll listener is retained for compatibility with the page shell.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({this.scrollOffset, super.key});

  final ValueListenable<double>? scrollOffset;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: palette.canvasGradient),
        child: CustomPaint(
          painter: _EditorialLinesPainter(
            color: palette.textPrimary.withValues(
              alpha: context.isDarkMode ? 0.035 : 0.045,
            ),
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _EditorialLinesPainter extends CustomPainter {
  const _EditorialLinesPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width * 0.82, size.height * 0.18);
    for (var index = 0; index < 5; index++) {
      final radius = size.width * (0.34 + index * 0.12);
      canvas.drawCircle(center, radius, paint);
    }
    canvas.drawLine(
      Offset(0, size.height * 0.92),
      Offset(size.width, size.height * 0.92),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _EditorialLinesPainter oldDelegate) =>
      oldDelegate.color != color;
}
