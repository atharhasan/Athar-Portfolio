import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/hover_tilt.dart';
import 'package:athar_portfolio/core/widgets/section_shell.dart';
import 'package:athar_portfolio/core/widgets/tech_chip.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/experience.dart';
import 'package:flutter/material.dart';

/// Career timeline. The connector line draws itself downward as each role
/// scrolls into view; on desktop the cards alternate sides.
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({required this.experiences, super.key});

  final List<Experience> experiences;

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      index: 2,
      title: 'Experience',
      subtitle:
          'Four years of shipping Flutter products for teams in the UK, Saudi Arabia, Canada and Egypt.',
      child: Column(
        children: <Widget>[
          for (int index = 0; index < experiences.length; index++)
            _TimelineEntry(
              experience: experiences[index],
              isLast: index == experiences.length - 1,
              alignLeft: index.isEven,
            ),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.experience,
    required this.isLast,
    required this.alignLeft,
  });

  final Experience experience;
  final bool isLast;

  /// Desktop only: which side of the spine the card sits on.
  final bool alignLeft;

  static const double _spineWidth = 24;

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final card = _ExperienceCard(experience: experience);

    return ScrollReveal(
      triggerFraction: 0.82,
      builder: (context, revealed) {
        // The spine is a positioned overlay stretched to the card's height by
        // the Stack. Deliberately not `IntrinsicHeight`: intrinsic sizing over
        // these nested flex trees costs a full extra dry layout per entry.
        final spine = _TimelineSpine(
          revealed: revealed,
          isLast: isLast,
          isCurrent: experience.isCurrent,
        );

        if (!isDesktop) {
          return Stack(
            children: <Widget>[
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: _spineWidth,
                child: spine,
              ),
              Padding(
                padding: const EdgeInsets.only(
                  left: _spineWidth + AppSpacing.md,
                  bottom: AppSpacing.lg,
                ),
                child: _AnimatedSide(revealed: revealed, fromLeft: false, child: card),
              ),
            ],
          );
        }

        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: Center(
                child: SizedBox(width: _spineWidth, child: spine),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: alignLeft
                      ? _AnimatedSide(revealed: revealed, fromLeft: true, child: card)
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: _spineWidth + AppSpacing.lg * 2),
                Expanded(
                  child: alignLeft
                      ? const SizedBox.shrink()
                      : _AnimatedSide(revealed: revealed, fromLeft: false, child: card),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Slides the card in from its own side of the timeline.
class _AnimatedSide extends StatelessWidget {
  const _AnimatedSide({
    required this.revealed,
    required this.fromLeft,
    required this.child,
  });

  final bool revealed;
  final bool fromLeft;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MotionConfig.reducedOf(context)) return child;

    return AnimatedSlide(
      offset: revealed ? Offset.zero : Offset(fromLeft ? -0.08 : 0.08, 0.06),
      duration: AppDurations.reveal,
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: revealed ? 1 : 0,
        duration: AppDurations.reveal,
        child: child,
      ),
    );
  }
}

class _TimelineSpine extends StatelessWidget {
  const _TimelineSpine({
    required this.revealed,
    required this.isLast,
    required this.isCurrent,
  });

  final bool revealed;
  final bool isLast;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final reduced = MotionConfig.reducedOf(context);

    return SizedBox(
      width: 24,
      child: Column(
        children: <Widget>[
          AnimatedScale(
            scale: revealed || reduced ? 1 : 0.2,
            duration: AppDurations.medium,
            curve: Curves.easeOutBack,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: palette.brandGradient,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: palette.cyan.withValues(alpha: isCurrent ? 0.55 : 0.25),
                    blurRadius: isCurrent ? 22 : 12,
                    spreadRadius: isCurrent ? 1 : -2,
                  ),
                ],
              ),
            ),
          ),
          if (!isLast)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: revealed || reduced ? 1 : 0),
                  duration: reduced ? Duration.zero : AppDurations.slow,
                  curve: Curves.easeOutCubic,
                  builder: (context, factor, _) {
                    // Painted rather than sized: a fractional height of zero
                    // reports an infinite intrinsic height, which the
                    // surrounding IntrinsicHeight cannot resolve.
                    return CustomPaint(
                      size: const Size(2, double.infinity),
                      painter: _ConnectorPainter(
                        progress: factor,
                        top: palette.cyan.withValues(alpha: 0.7),
                        bottom: palette.violet.withValues(alpha: 0.35),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Draws the timeline connector growing downward from the dot.
class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter({
    required this.progress,
    required this.top,
    required this.bottom,
  });

  final double progress;
  final Color top;
  final Color bottom;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || size.height <= 0) return;

    final rect = Rect.fromLTWH(
      (size.width - 2) / 2,
      0,
      2,
      size.height * progress.clamp(0.0, 1.0),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[top, bottom],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(_ConnectorPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.top != top ||
      oldDelegate.bottom != bottom;
}

class _ExperienceCard extends StatelessWidget {
  const _ExperienceCard({required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: HoverTilt(
        maxTilt: 0.03,
        lift: 1.012,
        child: GlassCard(
          accent: experience.isCurrent ? palette.cyan : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    experience.period,
                    style: AppTextStyles.mono(color: palette.cyan, fontSize: 11),
                  ),
                  if (experience.isCurrent)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                        color: palette.mint.withValues(alpha: 0.14),
                        border: Border.all(color: palette.mint.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        'CURRENT',
                        style: AppTextStyles.mono(color: palette.mint, fontSize: 9, letterSpacing: 1.4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(experience.role, style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      experience.company,
                      style: textTheme.titleSmall?.copyWith(color: palette.violet),
                    ),
                  ),
                  if (experience.location.isNotEmpty) ...<Widget>[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.place_outlined, size: 13, color: palette.textMuted),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        experience.location,
                        style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              for (final highlight in experience.highlights)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.cyan.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Expanded(
                        child: Text(highlight, style: textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
              if (experience.tech.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final tech in experience.tech) TechChip(tech, dense: true),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
