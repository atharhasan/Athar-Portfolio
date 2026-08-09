import 'package:athar_portfolio/core/animations/ambient_motion.dart';
import 'package:athar_portfolio/core/animations/animated_counter.dart';
import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/animations/typewriter_text.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/gradient_button.dart';
import 'package:athar_portfolio/core/widgets/gradient_text.dart';
import 'package:athar_portfolio/core/widgets/monogram_avatar.dart';
import 'package:athar_portfolio/features/contact/domain/entities/cv_source.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/cv_cubit.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/stat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// First impression: name, rotating roles, calls to action and headline stats.
class HeroSection extends StatelessWidget {
  const HeroSection({
    required this.profile,
    required this.stats,
    required this.onViewWork,
    required this.onContact,
    super.key,
  });

  final Profile profile;
  final List<Stat> stats;
  final VoidCallback onViewWork;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final avatarSize = context.responsive<double>(
      mobile: 190,
      tablet: 240,
      desktop: 300,
      wide: 330,
    );

    final copy = _HeroCopy(
      profile: profile,
      stats: stats,
      onViewWork: onViewWork,
      onContact: onContact,
    );
    final avatar = _HeroAvatar(initials: profile.initials, size: avatarSize);

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: MediaQuery.sizeOf(context).height * (isDesktop ? 1 : 0.94),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.pageGutter,
          AppSpacing.navBarHeight + AppSpacing.xxl,
          context.pageGutter,
          AppSpacing.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(flex: 6, child: copy),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(flex: 4, child: Center(child: avatar)),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(child: avatar),
                      const SizedBox(height: AppSpacing.xl),
                      copy,
                    ],
                  ),
                SizedBox(height: context.responsive<double>(mobile: AppSpacing.xl, desktop: AppSpacing.xxl)),
                const Center(child: _ScrollCue()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.profile,
    required this.stats,
    required this.onViewWork,
    required this.onContact,
  });

  final Profile profile;
  final List<Stat> stats;
  final VoidCallback onViewWork;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final nameStyle = textTheme.displayLarge?.copyWith(
      fontSize: context.responsive<double>(mobile: 40, tablet: 56, desktop: 68, wide: 76),
    );
    final roleStyle = textTheme.headlineSmall?.copyWith(
      color: palette.textPrimary,
      fontSize: context.responsive<double>(mobile: 20, tablet: 24, desktop: 28),
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _AvailabilityBadge(text: '${profile.availability} · ${profile.location}')
            .animate()
            .fadeIn(duration: AppDurations.medium)
            .slideY(begin: -0.4, curve: Curves.easeOutCubic),
        const SizedBox(height: AppSpacing.lg),
        Text(
          "Hi, I'm",
          style: AppTextStyles.mono(color: palette.cyan, fontSize: 14),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 120), duration: AppDurations.medium),
        const SizedBox(height: AppSpacing.sm),
        GradientText(profile.name, style: nameStyle)
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 200), duration: AppDurations.slow)
            .slideY(begin: 0.25, curve: Curves.easeOutCubic),
        const SizedBox(height: AppSpacing.md),
        TypewriterText(
          phrases: profile.roles,
          style: roleStyle,
          cursorColor: palette.cyan,
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 320), duration: AppDurations.medium),
        const SizedBox(height: AppSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(profile.summary, style: textTheme.bodyLarge),
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 420), duration: AppDurations.medium)
            .slideY(begin: 0.2, curve: Curves.easeOutCubic),
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: <Widget>[
            GradientButton(
              label: 'View my work',
              icon: Icons.rocket_launch_rounded,
              onPressed: onViewWork,
            ),
            GradientButton(
              label: 'Get in touch',
              icon: Icons.alternate_email_rounded,
              style: GradientButtonStyle.outlined,
              onPressed: onContact,
            ),
            _DownloadCvButton(profile: profile),
          ],
        )
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 520), duration: AppDurations.medium)
            .slideY(begin: 0.2, curve: Curves.easeOutCubic),
        const SizedBox(height: AppSpacing.xl),
        _StatsRow(stats: stats)
            .animate()
            .fadeIn(delay: const Duration(milliseconds: 640), duration: AppDurations.medium),
      ],
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GlassCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      radius: AppSpacing.radiusPill,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Stack(
            alignment: Alignment.center,
            children: <Widget>[
              PulseGlow(
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.mint.withValues(alpha: 0.35),
                  ),
                ),
              ),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(shape: BoxShape.circle, color: palette.mint),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Flexible(
            child: Text(
              text,
              style: AppTextStyles.mono(color: palette.textSecondary, fontSize: 11.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _DownloadCvButton extends StatelessWidget {
  const _DownloadCvButton({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final source = CvSource(
      assetPath: profile.cvAssetPath,
      externalUrl: profile.cvUrl,
    );

    return BlocConsumer<CvCubit, CvState>(
      listenWhen: (previous, current) => current is CvOpenFailed,
      listener: (context, state) {
        if (state is CvOpenFailed) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      // The button only exists once a CV is actually reachable.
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
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.lg,
      children: <Widget>[
        for (final stat in stats)
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => palette.brandGradient.createShader(
                  Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                ),
                child: AnimatedCounter(
                  value: stat.value,
                  suffix: stat.suffix,
                  style: textTheme.headlineMedium?.copyWith(
                    fontSize: context.responsive<double>(mobile: 26, desktop: 32),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                stat.label,
                style: AppTextStyles.mono(color: palette.textMuted, fontSize: 11),
              ),
            ],
          ),
      ],
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  const _HeroAvatar({required this.initials, required this.size});

  final String initials;
  final double size;

  static const List<String> _badges = <String>['Flutter', 'Dart', 'Bloc', 'Firebase'];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return SizedBox(
      width: size * 1.5,
      height: size * 1.35,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          FloatBob(child: MonogramAvatar(initials: initials, size: size)),
          // Floating tech badges, each drifting on its own offset clock.
          for (int index = 0; index < _badges.length; index++)
            Align(
              alignment: switch (index) {
                0 => const Alignment(-1, -0.75),
                1 => const Alignment(1, -0.35),
                2 => const Alignment(-0.95, 0.65),
                _ => const Alignment(0.9, 0.85),
              },
              child: FloatBob(
                distance: 6 + index * 1.5,
                delay: Duration(milliseconds: 300 * index),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md - 4,
                    vertical: AppSpacing.sm - 2,
                  ),
                  radius: AppSpacing.radiusPill,
                  accent: <Color>[
                    palette.cyan,
                    palette.violet,
                    palette.magenta,
                    palette.mint,
                  ][index],
                  child: Text(
                    _badges[index],
                    style: AppTextStyles.mono(color: palette.textSecondary, fontSize: 11),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScrollCue extends StatelessWidget {
  const _ScrollCue();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final reduced = MotionConfig.reducedOf(context);

    final cue = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'SCROLL',
          style: AppTextStyles.mono(color: palette.textMuted, fontSize: 10, letterSpacing: 3),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: 22,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: palette.glassBorder),
          ),
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            width: 3,
            height: 7,
            decoration: BoxDecoration(
              color: palette.cyan,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );

    if (reduced) return cue;

    return cue
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(begin: -4, end: 6, duration: const Duration(milliseconds: 1400), curve: Curves.easeInOut)
        .fadeIn(begin: 0.55, duration: const Duration(milliseconds: 1400));
  }
}
