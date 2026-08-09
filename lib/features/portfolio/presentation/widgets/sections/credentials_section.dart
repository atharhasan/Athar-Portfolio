import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/hover_tilt.dart';
import 'package:athar_portfolio/core/widgets/section_shell.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/credential.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/education.dart';
import 'package:flutter/material.dart';

/// Courses, certifications and the degree that started it all.
class CredentialsSection extends StatelessWidget {
  const CredentialsSection({
    required this.credentials,
    required this.education,
    super.key,
  });

  final List<Credential> credentials;
  final List<Education> education;

  @override
  Widget build(BuildContext context) {
    final courses = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ColumnHeader(icon: Icons.workspace_premium_rounded, label: 'Courses & certifications'),
        const SizedBox(height: AppSpacing.md),
        ...staggerReveal(<Widget>[
          for (final credential in credentials)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _CredentialCard(credential: credential),
            ),
        ]),
      ],
    );

    final degrees = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ColumnHeader(icon: Icons.school_rounded, label: 'Education'),
        const SizedBox(height: AppSpacing.md),
        ...staggerReveal(<Widget>[
          for (final degree in education)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _EducationCard(education: degree),
            ),
        ]),
        const SizedBox(height: AppSpacing.sm),
        RevealOnScroll(child: const _SelfTaughtNote()),
      ],
    );

    return SectionShell(
      index: 5,
      title: 'Credentials',
      subtitle: 'From an accounting degree to shipping production Flutter — the long way round.',
      child: context.isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: 6, child: courses),
                const SizedBox(width: AppSpacing.xxl),
                Expanded(flex: 5, child: degrees),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                courses,
                const SizedBox(height: AppSpacing.xl),
                degrees,
              ],
            ),
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return RevealOnScroll(
      child: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: palette.violet),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label.toUpperCase(),
            style: AppTextStyles.mono(color: palette.textSecondary, fontSize: 10, letterSpacing: 1.8),
          ),
        ],
      ),
    );
  }
}

class _CredentialCard extends StatelessWidget {
  const _CredentialCard({required this.credential});

  final Credential credential;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return HoverTilt(
      maxTilt: 0.03,
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: palette.glassBorder),
                color: palette.cyan.withValues(alpha: 0.10),
              ),
              child: Icon(Icons.verified_rounded, size: 16, color: palette.cyan),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(credential.title, style: textTheme.titleSmall?.copyWith(color: palette.textPrimary)),
                  const SizedBox(height: 2),
                  Text(credential.issuer, style: textTheme.bodySmall),
                  if (credential.note.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      credential.note,
                      style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              credential.period,
              style: AppTextStyles.mono(color: palette.textMuted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _EducationCard extends StatelessWidget {
  const _EducationCard({required this.education});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      strong: true,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            education.period,
            style: AppTextStyles.mono(color: palette.magenta, fontSize: 10),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(education.degree, style: textTheme.titleSmall?.copyWith(color: palette.textPrimary)),
          const SizedBox(height: AppSpacing.xs),
          Text('${education.school} · ${education.location}', style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _SelfTaughtNote extends StatelessWidget {
  const _SelfTaughtNote();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      accent: palette.mint,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.trending_up_rounded, size: 16, color: palette.mint),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              'Career-switched into software in 2019 and have been shipping mobile products '
              'professionally ever since — the degree is in commerce, the craft is self-built.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
