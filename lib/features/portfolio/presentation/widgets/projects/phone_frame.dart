import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Device chrome around a running mock: bezel, dynamic-island pill, status bar
/// and a glass glare sweep.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    required this.child,
    required this.accent,
    this.width = 240,
    super.key,
  });

  final Widget child;
  final Color accent;
  final double width;

  static const double _aspectRatio = 9 / 19;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = width * 0.14;

    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: _aspectRatio,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: const Color(0xFF080B16),
            border: Border.all(color: palette.glassBorder, width: 2),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: accent.withValues(alpha: 0.30),
                blurRadius: 48,
                spreadRadius: -12,
                offset: const Offset(0, 18),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 30,
                spreadRadius: -14,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          padding: const EdgeInsets.all(5),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - 5),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ColoredBox(
                  color: const Color(0xFF0B1020),
                  child: Column(
                    children: <Widget>[
                      _StatusBar(accent: accent),
                      Expanded(child: child),
                    ],
                  ),
                ),
                // Glass glare.
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          Colors.white.withValues(alpha: 0.07),
                          Colors.transparent,
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.03),
                        ],
                        stops: const <double>[0, 0.35, 0.75, 1],
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: width * 0.28,
                    height: width * 0.075,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 9, 12, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            '9:41',
            style: AppTextStyles.mono(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 8,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
          Row(
            children: <Widget>[
              Icon(Icons.wifi_rounded, size: 9, color: Colors.white.withValues(alpha: 0.7)),
              const SizedBox(width: 3),
              Icon(
                Icons.signal_cellular_alt_rounded,
                size: 9,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 3),
              Container(
                width: 14,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 0.8),
                ),
                padding: const EdgeInsets.all(1),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: 0.75,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
