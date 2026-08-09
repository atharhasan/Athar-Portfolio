import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/di/injection_container.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/glass_card.dart';
import 'package:athar_portfolio/core/widgets/section_shell.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_form_cubit.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_links_cubit.dart';
import 'package:athar_portfolio/features/contact/presentation/widgets/contact_form.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/contact_channel.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every way to reach Athar, plus a form that hands the message to the
/// visitor's own mail client.
class ContactSection extends StatelessWidget {
  const ContactSection({
    required this.profile,
    required this.channels,
    super.key,
  });

  final Profile profile;
  final List<ContactChannel> channels;

  @override
  Widget build(BuildContext context) {
    // ContactLinksCubit is provided by the page — the projects carousel opens
    // store listings through the same one.
    return BlocProvider<ContactFormCubit>(
      create: (_) => sl<ContactFormCubit>(),
      child: SectionShell(
          index: 6,
          title: "Let's build something",
          subtitle:
              'Available for senior Flutter roles and product work. The fastest route is email or WhatsApp — '
              'I answer within a day.',
          child: context.isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 5, child: _ChannelList(channels: channels)),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(
                      flex: 6,
                      child: RevealOnScroll(
                        delay: const Duration(milliseconds: 120),
                        child: ContactForm(recipient: profile.email),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _ChannelList(channels: channels),
                    const SizedBox(height: AppSpacing.xl),
                    RevealOnScroll(child: ContactForm(recipient: profile.email)),
                  ],
                ),
      ),
    );
  }
}

class _ChannelList extends StatelessWidget {
  const _ChannelList({required this.channels});

  final List<ContactChannel> channels;

  static IconData _iconFor(ContactChannelType type) => switch (type) {
        ContactChannelType.email => Icons.mail_outline_rounded,
        ContactChannelType.phone => Icons.call_outlined,
        ContactChannelType.whatsapp => Icons.chat_bubble_outline_rounded,
        ContactChannelType.linkedin => Icons.work_outline_rounded,
        ContactChannelType.github => Icons.code_rounded,
        ContactChannelType.location => Icons.place_outlined,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ...staggerReveal(<Widget>[
          for (final channel in channels)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
              child: _ChannelTile(channel: channel, icon: _iconFor(channel.type)),
            ),
        ]),
      ],
    );
  }
}

class _ChannelTile extends StatefulWidget {
  const _ChannelTile({required this.channel, required this.icon});

  final ContactChannel channel;
  final IconData icon;

  @override
  State<_ChannelTile> createState() => _ChannelTileState();
}

class _ChannelTileState extends State<_ChannelTile> {
  bool _hovered = false;
  bool _justCopied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.channel.value));
    if (!mounted) return;
    setState(() => _justCopied = true);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (mounted) setState(() => _justCopied = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final channel = widget.channel;
    final accent = switch (channel.type) {
      ContactChannelType.email => palette.cyan,
      ContactChannelType.phone => palette.violet,
      ContactChannelType.whatsapp => palette.mint,
      ContactChannelType.linkedin => palette.cyan,
      ContactChannelType.github => palette.magenta,
      ContactChannelType.location => palette.textMuted,
    };

    return MouseRegion(
      cursor: channel.isLaunchable ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: channel.isLaunchable
            ? () => context.read<ContactLinksCubit>().open(channel.url)
            : null,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(_hovered && channel.isLaunchable ? 6 : 0, 0, 0),
          child: GlassCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            accent: _hovered && channel.isLaunchable ? accent : null,
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    color: accent.withValues(alpha: 0.12),
                    border: Border.all(color: accent.withValues(alpha: 0.3)),
                  ),
                  child: Icon(widget.icon, size: 17, color: accent),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        channel.label.toUpperCase(),
                        style: AppTextStyles.mono(
                          color: palette.textMuted,
                          fontSize: 9,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        channel.value,
                        style: textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (channel.isCopyable)
                  IconButton(
                    tooltip: 'Copy',
                    onPressed: _copy,
                    icon: AnimatedSwitcher(
                      duration: AppDurations.fast,
                      child: Icon(
                        _justCopied ? Icons.check_rounded : Icons.copy_rounded,
                        key: ValueKey<bool>(_justCopied),
                        size: 16,
                        color: _justCopied ? palette.mint : palette.textMuted,
                      ),
                    ),
                  )
                else if (channel.isLaunchable)
                  Icon(Icons.arrow_outward_rounded, size: 16, color: palette.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
