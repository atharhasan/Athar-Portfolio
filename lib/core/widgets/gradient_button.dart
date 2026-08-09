import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

enum GradientButtonStyle { filled, outlined }

/// Primary call-to-action: gradient fill, glow that swells on hover, and a
/// small press-down. Built on [InkWell] so focus, keyboard activation and
/// semantics come for free.
class GradientButton extends StatefulWidget {
  const GradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = GradientButtonStyle.filled,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GradientButtonStyle style;

  /// Stretches to the available width — used in the mobile contact form.
  final bool expand;

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final filled = widget.style == GradientButtonStyle.filled;
    final enabled = widget.onPressed != null;
    final reduced = MotionConfig.reducedOf(context);
    final active = _hovered && enabled;

    final foreground = filled
        ? (context.isDarkMode ? const Color(0xFF04070F) : Colors.white)
        : palette.textPrimary;

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.icon != null) ...<Widget>[
          Icon(widget.icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
          ),
        ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: reduced ? 1 : (_pressed ? 0.97 : (active ? 1.03 : 1)),
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            gradient: filled ? palette.brandGradient : null,
            color: filled ? null : palette.glassFill,
            border: filled
                ? null
                : Border.all(
                    color: active ? palette.cyan.withValues(alpha: 0.8) : palette.glassBorder,
                  ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: (filled ? palette.violet : palette.cyan)
                    .withValues(alpha: active ? 0.45 : 0.18),
                blurRadius: active ? 34 : 20,
                spreadRadius: active ? -4 : -8,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg + 2,
                  vertical: AppSpacing.md - 2,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
