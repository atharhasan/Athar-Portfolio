import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Appears once the visitor is well down the page.
class ScrollToTopButton extends StatelessWidget {
  const ScrollToTopButton({
    required this.scrollOffset,
    required this.onPressed,
    this.threshold = 600,
    super.key,
  });

  final ValueListenable<double> scrollOffset;
  final VoidCallback onPressed;
  final double threshold;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ValueListenableBuilder<double>(
      valueListenable: scrollOffset,
      builder: (context, offset, child) {
        final visible = offset > threshold;
        return AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, 1.6),
          duration: AppDurations.medium,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: AppDurations.medium,
            child: IgnorePointer(ignoring: !visible, child: child),
          ),
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: palette.brandGradient,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: palette.violet.withValues(alpha: 0.4),
              blurRadius: 24,
              spreadRadius: -6,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Icon(
                Icons.arrow_upward_rounded,
                color:
                    context.isDarkMode ? const Color(0xFF21172F) : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
