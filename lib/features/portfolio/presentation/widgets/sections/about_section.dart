import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/hover_tilt.dart';
import 'package:athar_portfolio/core/widgets/section_shell.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/experience.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:flutter/material.dart';

/// Narrative block: what he does, plus a quick-facts card.
class AboutSection extends StatelessWidget {
  const AboutSection({
    required this.profile,
    required this.experiences,
    super.key,
  });

  final Profile profile;
  final List<Experience> experiences;

  @override
  Widget build(BuildContext context) {
    final story = _AboutStory(profile: profile);
    final facts = _QuickFacts(profile: profile, experiences: experiences);

    return SectionShell(
      index: 1,
      title: 'About me',
      subtitle: profile.focus,
      child: context.isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: 6, child: story),
                const SizedBox(width: AppSpacing.xxl),
                Expanded(flex: 4, child: facts),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                story,
                const SizedBox(height: AppSpacing.xl),
                facts,
              ],
            ),
    );
  }
}

class _AboutStory extends StatelessWidget {
  const _AboutStory({required this.profile});

  final Profile profile;

  static const List<({IconData icon, String title, String body})> _pillars =
      <({IconData icon, String title, String body})>[
    (
      icon: Icons.architecture_rounded,
      title: 'Architecture first',
      body:
          'Modular, feature-based Clean Architecture with strict layer boundaries — codebases that survive their third year.',
    ),
    (
      icon: Icons.bolt_rounded,
      title: 'Real-time by default',
      body:
          'Chat, voice, video, live tracking and presence — built on Agora, Firestore, WebSocket and SignalR.',
    ),
    (
      icon: Icons.verified_rounded,
      title: 'Shipped, not shelved',
      body:
          'Two production apps published to the App Store and Google Play in six months, still at a 0% crash rate.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        RevealOnScroll(
          child: Text(profile.summary, style: textTheme.bodyLarge),
        ),
        const SizedBox(height: AppSpacing.xl),
        ...staggerReveal(<Widget>[
          for (final pillar in _pillars)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _PillarTile(
                icon: pillar.icon,
                title: pillar.title,
                body: pillar.body,
              ),
            ),
        ]),
      ],
    );
  }
}

class _PillarTile extends StatelessWidget {
  const _PillarTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              color: palette.cyan.withValues(alpha: 0.12),
              border: Border.all(color: palette.cyan.withValues(alpha: 0.28)),
            ),
            child: Icon(icon, size: 18, color: palette.cyan),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(body, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickFacts extends StatelessWidget {
  const _QuickFacts({required this.profile, required this.experiences});

  final Profile profile;
  final List<Experience> experiences;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    Experience? current;
    for (final experience in experiences) {
      if (experience.isCurrent) {
        current = experience;
        break;
      }
    }

    final facts = <({String label, String value})>[
      (label: 'Based in', value: profile.location),
      (label: 'Availability', value: profile.availability),
      if (current != null) (label: 'Currently', value: '${current.role} @ ${current.company}'),
      (label: 'Focus', value: 'Flutter · Clean Architecture · Real-time'),
      (label: 'Domains', value: 'LegalTech · Transport · AI · Marketplace'),
    ];

    return RevealOnScroll(
      offsetY: 0.1,
      delay: const Duration(milliseconds: 120),
      child: HoverTilt(
        maxTilt: 0.035,
        lift: 1.01,
        child: GlassCard(
          strong: true,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.badge_outlined, size: 18, color: palette.violet),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Quick facts', style: textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final fact in facts) ...<Widget>[
                Text(
                  fact.label.toUpperCase(),
                  style: AppTextStyles.mono(color: palette.textMuted, fontSize: 10, letterSpacing: 1.8),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(fact.value, style: textTheme.bodyMedium?.copyWith(color: palette.textPrimary)),
                if (fact != facts.last) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Divider(height: 1, color: palette.glassBorder),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
