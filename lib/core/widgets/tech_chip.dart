import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Monospace pill used for technologies and skills. Glows on hover.
class TechChip extends StatefulWidget {
  const TechChip(
    this.label, {
    this.accent,
    this.dense = false,
    super.key,
  });

  final String label;
  final Color? accent;
  final bool dense;

  @override
  State<TechChip> createState() => _TechChipState();
}

class _TechChipState extends State<TechChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = widget.accent ?? palette.cyan;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: widget.dense ? AppSpacing.sm + 2 : AppSpacing.md - 2,
          vertical: widget.dense ? 5 : AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          color: _hovered
              ? accent.withValues(alpha: 0.16)
              : palette.glassFill.withValues(alpha: palette.glassFill.a * 0.9),
          border: Border.all(
            color: _hovered ? accent.withValues(alpha: 0.7) : palette.glassBorder,
          ),
          boxShadow: _hovered
              ? <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: 0.28),
                    blurRadius: 18,
                    spreadRadius: -4,
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Text(
          widget.label,
          style: AppTextStyles.mono(
            color: _hovered ? palette.textPrimary : palette.textSecondary,
            fontSize: widget.dense ? 11 : 12,
            letterSpacing: 0.6,
          ),
        ),
      ),
    );
  }
}
