import 'dart:ui' as ui;

import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/tech_chip.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_links_cubit.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/store_link_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Full case study. A frosted sheet on mobile, a centred glass dialog on
/// desktop — same content, presented the way each platform expects.
Future<void> showProjectDetail(BuildContext context, Project project) {
  final accent = context.palette.cyan;

  // A modal lives on its own route, so the page's providers are not in scope:
  // the cubit is captured here and handed down explicitly.
  final linksCubit = context.read<ContactLinksCubit>();

  Widget panel() => BlocProvider<ContactLinksCubit>.value(
        value: linksCubit,
        child: _DetailPanel(project: project, accent: accent),
      );

  if (context.isDesktop) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (dialogContext) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 640),
          child: Material(color: Colors.transparent, child: panel()),
        ),
      ),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => FractionallySizedBox(
      heightFactor: 0.88,
      child: panel(),
    ),
  );
}

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({required this.project, required this.accent});

  final Project project;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: palette.canvasBottom.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            project.period,
                            style:
                                AppTextStyles.mono(color: accent, fontSize: 11),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(project.name, style: textTheme.headlineSmall),
                          const SizedBox(height: 2),
                          Text(
                            '${project.tagline} · ${project.company}',
                            style: textTheme.bodySmall
                                ?.copyWith(color: palette.textMuted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: palette.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(project.description, style: textTheme.bodyLarge),
                        if (project.isPublished) ...<Widget>[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'AVAILABLE ON',
                            style: AppTextStyles.mono(
                              color: palette.textMuted,
                              fontSize: 10,
                              letterSpacing: 1.8,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm + 2,
                            runSpacing: AppSpacing.sm + 2,
                            children: <Widget>[
                              for (final link in project.storeLinks)
                                StoreLinkButton(link: link, accent: accent),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'WHAT I BUILT',
                          style: AppTextStyles.mono(
                            color: palette.textMuted,
                            fontSize: 10,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        for (final highlight in project.highlights)
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    highlight,
                                    style: textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: <Widget>[
                            for (final tech in project.tech)
                              TechChip(tech, accent: accent),
                          ],
                        ),
                      ],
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
