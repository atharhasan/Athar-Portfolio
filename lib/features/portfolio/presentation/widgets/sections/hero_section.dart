import 'package:athar_portfolio/core/animations/animated_counter.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_colors.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/gradient_button.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/cv_cubit.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/project.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/stat.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/phone_frame.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/projects/project_mock_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

/// A first screen with clear hierarchy and a real preview of the work.
class HeroSection extends StatelessWidget {
  const HeroSection({
    required this.profile,
    required this.stats,
    required this.onViewWork,
    required this.onContact,
    this.featuredProject,
    super.key,
  });

  final Profile profile;
  final List<Stat> stats;
  final Project? featuredProject;
  final VoidCallback onViewWork;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final desktop = context.isDesktop;
    final copy = _HeroCopy(
      profile: profile,
      onViewWork: onViewWork,
      onContact: onContact,
    );
    final visual = _HeroVisual(project: featuredProject);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pageGutter,
        AppSpacing.navBarHeight + (desktop ? 100 : 62),
        context.pageGutter,
        desktop ? 64 : 40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(flex: 6, child: copy),
                    const SizedBox(width: 48),
                    Expanded(flex: 4, child: visual),
                  ],
                )
              else ...<Widget>[
                copy,
                const SizedBox(height: 48),
                visual,
              ],
              const SizedBox(height: 64),
              _StatsRow(stats: stats),
              const SizedBox(height: 32),
              Divider(color: context.palette.glassBorder),
              const SizedBox(height: 16),
              Text(
                'FLUTTER  /  CLEAN ARCHITECTURE  /  REAL-TIME SYSTEMS',
                style: AppTextStyles.mono(
                  color: context.palette.textMuted,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.profile,
    required this.onViewWork,
    required this.onContact,
  });

  final Profile profile;
  final VoidCallback onViewWork;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final introduction = profile.summary.split('. ').first;
    final headingSize = context.responsive<double>(
      mobile: 47,
      tablet: 64,
      desktop: 71,
      wide: 82,
    );
    final heading = Theme.of(context).textTheme.displayLarge!.copyWith(
          fontSize: headingSize,
          height: 1.02,
          letterSpacing: -3,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 7,
              height: 7,
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: palette.mint),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                profile.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mono(
                  color: palette.textSecondary,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              ' / ${profile.location.toUpperCase()}',
              style: AppTextStyles.mono(
                color: palette.textMuted,
                fontSize: 10,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('Building mobile\nexperiences', style: heading),
        Text(
          'with purpose.',
          style: GoogleFonts.playfairDisplay(
            color: palette.cyan,
            fontSize: headingSize * 0.92,
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.italic,
            letterSpacing: -2.4,
            height: 1.18,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          profile.headline.toUpperCase(),
          style: AppTextStyles.mono(
            color: palette.cyan,
            fontSize: 11,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            introduction.endsWith('.') ? introduction : '$introduction.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            GradientButton(
              label: 'Explore my work',
              icon: Icons.arrow_forward_rounded,
              onPressed: onViewWork,
            ),
            GradientButton(
              label: 'Get in touch',
              icon: Icons.north_east_rounded,
              style: GradientButtonStyle.outlined,
              onPressed: onContact,
            ),
            _DownloadCvButton(profile: profile),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          profile.availability,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual({required this.project});

  final Project? project;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final selected = project;
    final height = context.isDesktop ? 580.0 : 460.0;
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.glassFill,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: palette.glassBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: _VisualLinesPainter(
                    color: palette.cyan.withValues(alpha: 0.1),
                  ),
                ),
              ),
              if (selected != null)
                Align(
                  alignment: const Alignment(0.25, 1.1),
                  child: Transform.rotate(
                    angle: -0.10,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: PhoneFrame(
                        width: context.isDesktop ? 258 : 208,
                        accent: AppColors.cyan,
                        child: ProjectMockView(
                          mock: selected.mock,
                          accent: AppColors.cyan,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 26,
                left: 26,
                child: Text(
                  'SELECTED WORK  /  01',
                  style: AppTextStyles.mono(
                    color: palette.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ),
              Positioned(
                left: 20,
                bottom: 22,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.glassBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '01  /  FEATURED PROJECT',
                        style: AppTextStyles.mono(
                          color: palette.cyan,
                          fontSize: 9,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        selected?.name ?? 'Flutter development',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VisualLinesPainter extends CustomPainter {
  const _VisualLinesPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.55, size.height * 0.5),
        size.width * (0.24 + i * 0.12),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VisualLinesPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DownloadCvButton extends StatelessWidget {
  const _DownloadCvButton({required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final source =
        CvSource(assetPath: profile.cvAssetPath, externalUrl: profile.cvUrl);
    return BlocConsumer<CvCubit, CvState>(
      listenWhen: (previous, current) => current is CvOpenFailed,
      listener: (context, state) {
        if (state is CvOpenFailed) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      buildWhen: (previous, current) => current is! CvOpenFailed,
      builder: (context, state) {
        if (state is! CvReady) return const SizedBox.shrink();
        return GradientButton(
          label: 'Download CV',
          icon: Icons.file_download_outlined,
          style: GradientButtonStyle.outlined,
          onPressed: () => context.read<CvCubit>().open(source),
        );
      },
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});
  final List<Stat> stats;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Wrap(
      spacing: 42,
      runSpacing: 24,
      children: <Widget>[
        for (final stat in stats)
          SizedBox(
            width: context.isDesktop ? 220 : 140,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AnimatedCounter(
                  value: stat.value,
                  suffix: stat.suffix,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontSize: 38, color: palette.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(stat.label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}
