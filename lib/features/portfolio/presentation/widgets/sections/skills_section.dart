import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/hover_tilt.dart';
import 'package:athar_portfolio/core/widgets/marquee_row.dart';
import 'package:athar_portfolio/core/widgets/section_shell.dart';
import 'package:athar_portfolio/core/widgets/tech_chip.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/skill_group.dart';
import 'package:flutter/material.dart';

/// Skill groups as glass cards, plus a ticker of everything in the toolbox.
class SkillsSection extends StatelessWidget {
  const SkillsSection({
    required this.skillGroups,
    required this.allSkills,
    super.key,
  });

  final List<SkillGroup> skillGroups;
  final List<String> allSkills;

  static IconData iconFor(SkillIcon icon) => switch (icon) {
        SkillIcon.mobile => Icons.phone_iphone_rounded,
        SkillIcon.architecture => Icons.account_tree_rounded,
        SkillIcon.map => Icons.map_rounded,
        SkillIcon.state => Icons.hub_rounded,
        SkillIcon.security => Icons.shield_rounded,
        SkillIcon.devops => Icons.rocket_launch_rounded,
        SkillIcon.ai => Icons.auto_awesome_rounded,
        SkillIcon.testing => Icons.science_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final columns = context.responsive<int>(mobile: 1, tablet: 2, desktop: 3);
    final half = (allSkills.length / 2).ceil();

    return SectionShell(
      index: 4,
      title: 'Skills',
      subtitle:
          'The toolbox behind four years of production Flutter — grouped the way I actually use it.',
      child: Column(
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = AppSpacing.md;
              final cardWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: <Widget>[
                  for (int index = 0; index < skillGroups.length; index++)
                    SizedBox(
                      width: cardWidth,
                      child: RevealOnScroll(
                        delay: Duration(milliseconds: 60 * (index % columns)),
                        scaleFrom: 0.96,
                        child: _SkillGroupCard(group: skillGroups[index]),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.xxl),
          // Two tickers running opposite ways read as motion without demanding
          // that anything be read.
          MarqueeRow(
            children: <Widget>[
              for (final skill in allSkills.take(half)) TechChip(skill, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          MarqueeRow(
            reverse: true,
            children: <Widget>[
              for (final skill in allSkills.skip(half))
                TechChip(skill, dense: true, accent: context.palette.violet),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkillGroupCard extends StatelessWidget {
  const _SkillGroupCard({required this.group});

  final SkillGroup group;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return HoverTilt(
      maxTilt: 0.04,
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.lg - 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    gradient: LinearGradient(
                      colors: <Color>[
                        palette.cyan.withValues(alpha: 0.22),
                        palette.violet.withValues(alpha: 0.18),
                      ],
                    ),
                    border: Border.all(color: palette.glassBorder),
                  ),
                  child: Icon(
                    SkillsSection.iconFor(group.icon),
                    size: 17,
                    color: palette.cyan,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Text(
                    group.title,
                    style: textTheme.titleSmall?.copyWith(color: palette.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final skill in group.skills) TechChip(skill, dense: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
