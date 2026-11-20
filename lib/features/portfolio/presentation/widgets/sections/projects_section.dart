import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_colors.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/section_shell.dart';
import 'package:athar_portfolio/core/widgets/tech_chip.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/phone_frame.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_detail_sheet.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_mock_view.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/store_link_button.dart';
import 'package:flutter/material.dart';

/// Editorial project stories with the live app previews and direct store links.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({required this.projects, super.key});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      index: 3,
      title: 'Selected work',
      subtitle:
          'A closer look at products I built across legal services, commerce, travel, transportation, and booking.',
      child: Column(
        children: <Widget>[
          for (var index = 0; index < projects.length; index++) ...<Widget>[
            _ProjectStory(project: projects[index], number: index + 1),
            if (index != projects.length - 1) const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

class _ProjectStory extends StatelessWidget {
  const _ProjectStory({required this.project, required this.number});

  final Project project;
  final int number;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final desktop = context.isDesktop;
    final preview = _ProjectPreview(project: project, number: number);
    final copy = _ProjectCopy(project: project);
    return Container(
      decoration: BoxDecoration(
        color: palette.glassFill,
        border: Border.all(color: palette.glassBorder),
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: 5, child: preview),
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: copy,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(height: 370, child: preview),
                Padding(padding: const EdgeInsets.all(24), child: copy),
              ],
            ),
    );
  }
}

class _ProjectPreview extends StatelessWidget {
  const _ProjectPreview({required this.project, required this.number});

  final Project project;
  final int number;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const accent = AppColors.cyan;
    return SizedBox(
      height: context.isDesktop ? 510 : 370,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color:
              palette.cyan.withValues(alpha: context.isDarkMode ? 0.09 : 0.08),
          border: Border(
            right: context.isDesktop
                ? BorderSide(color: palette.glassBorder)
                : BorderSide.none,
            bottom: context.isDesktop
                ? BorderSide.none
                : BorderSide(color: palette.glassBorder),
          ),
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: 24,
              left: 24,
              child: Text(
                '${number.toString().padLeft(2, '0')} / ${project.company.toUpperCase()}',
                style: AppTextStyles.mono(
                  color: palette.textSecondary,
                  fontSize: 10,
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 1.13),
              child: Transform.rotate(
                angle: number.isEven ? 0.08 : -0.08,
                child: PhoneFrame(
                  width: context.isDesktop ? 240 : 225,
                  accent: accent,
                  child: ProjectMockView(mock: project.mock, accent: accent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCopy extends StatelessWidget {
  const _ProjectCopy({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          project.period.toUpperCase(),
          style: AppTextStyles.mono(color: palette.cyan, fontSize: 10),
        ),
        const SizedBox(height: 16),
        Text(
          project.name,
          style: textTheme.headlineLarge?.copyWith(
            fontSize: context.isDesktop ? 42 : 34,
            height: 1.08,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          project.tagline,
          style: textTheme.titleMedium?.copyWith(color: palette.cyan),
        ),
        const SizedBox(height: 18),
        Text(project.description, style: textTheme.bodyLarge),
        const SizedBox(height: 22),
        for (final highlight in project.highlights.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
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
                      color: palette.cyan,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(child: Text(highlight, style: textTheme.bodyMedium)),
              ],
            ),
          ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: <Widget>[
            for (final tech in project.tech.take(4))
              TechChip(tech, dense: true, accent: palette.cyan),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            TextButton.icon(
              onPressed: () => showProjectDetail(context, project),
              icon: const Icon(Icons.arrow_outward_rounded, size: 18),
              label: const Text('View case study'),
              style: TextButton.styleFrom(
                foregroundColor: palette.textPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                backgroundColor: palette.cyan.withValues(alpha: 0.16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            for (final link in project.storeLinks)
              StoreLinkButton(link: link, accent: palette.cyan),
          ],
        ),
      ],
    );
  }
}
