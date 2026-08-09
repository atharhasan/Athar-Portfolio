import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/section_shell.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_carousel.dart';
import 'package:flutter/material.dart';

/// The showcase: every project runs a live miniature of itself inside a phone.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({required this.projects, super.key});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return SectionShell(
      index: 3,
      title: 'Projects',
      subtitle:
          'Every phone below is running a miniature of the real app — no screenshots. '
          'Drag the deck, fling it, or tap a phone for the full case study.',
      child: Column(
        children: <Widget>[
          // Only the section wrapper reveals; the carousel manages its own
          // ticker so off-screen mocks stop animating.
          ScrollReveal(
            keepAliveOnce: false,
            triggerFraction: 1,
            builder: (context, visible) => TickerMode(
              enabled: visible,
              child: ProjectCarousel(projects: projects),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          RevealOnScroll(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  context.isDesktop ? Icons.mouse_outlined : Icons.swipe_rounded,
                  size: 14,
                  color: palette.textMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    context.isDesktop
                        ? 'Drag or use ← → · tap a phone to open the case study'
                        : 'Swipe · tap a phone to open the case study',
                    style: AppTextStyles.mono(color: palette.textMuted, fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
