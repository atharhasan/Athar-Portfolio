import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/tech_chip.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/phone_frame.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_mock_view.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/store_link_button.dart';
import 'package:flutter/material.dart';

/// One carousel item: a phone running the project's mini-app, with its caption
/// underneath.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    required this.project,
    required this.phoneWidth,
    required this.onOpenDetails,
    super.key,
  });

  final Project project;
  final double phoneWidth;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final accent = Color(project.accentArgb);

    return Semantics(
      button: true,
      label: 'Open case study for ${project.name}',
      child: GestureDetector(
        onTap: onOpenDetails,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Column(
            children: <Widget>[
              // The phone takes whatever height the caption leaves it and
              // scales to fit, so different text lengths and font metrics can
              // never overflow the carousel.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  child: PhoneFrame(
                    accent: accent,
                    width: phoneWidth,
                    child: ProjectMockView(mock: project.mock, accent: accent),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              GlassCard(
                accent: accent,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            project.name,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(Icons.north_east_rounded, size: 15, color: accent),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${project.tagline} · ${project.company}',
                      style: AppTextStyles.mono(color: palette.textMuted, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (project.isPublished) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      PublishedBadge(storeLinks: project.storeLinks),
                    ],
                    const SizedBox(height: AppSpacing.sm + 2),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final tech in project.tech.take(3))
                          TechChip(tech, dense: true, accent: accent),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
