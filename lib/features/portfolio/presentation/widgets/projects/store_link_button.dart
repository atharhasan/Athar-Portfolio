import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_links_cubit.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/store_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

IconData _iconFor(AppStoreKind store) => switch (store) {
      AppStoreKind.googlePlay => Icons.android_rounded,
      AppStoreKind.appStore => Icons.apple_rounded,
    };

/// Opens a published listing. Deliberately a real button with a comfortable
/// tap target — these are the highest-intent links on the page.
class StoreLinkButton extends StatefulWidget {
  const StoreLinkButton({
    required this.link,
    required this.accent,
    super.key,
  });

  final StoreLink link;
  final Color accent;

  @override
  State<StoreLinkButton> createState() => _StoreLinkButtonState();
}

class _StoreLinkButtonState extends State<StoreLinkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = widget.accent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: InkWell(
          onTap: () => context.read<ContactLinksCubit>().open(widget.link.url),
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: AnimatedContainer(
            duration: AppDurations.fast,
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md - 2,
              vertical: AppSpacing.sm + 2,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              color:
                  _hovered ? accent.withValues(alpha: 0.18) : palette.glassFill,
              border: Border.all(
                color: _hovered
                    ? accent.withValues(alpha: 0.8)
                    : accent.withValues(alpha: 0.35),
              ),
              boxShadow: _hovered
                  ? <BoxShadow>[
                      BoxShadow(
                        color: accent.withValues(alpha: 0.3),
                        blurRadius: 22,
                        spreadRadius: -6,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(_iconFor(widget.link.store), size: 16, color: accent),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    widget.link.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: palette.textPrimary,
                          fontSize: 13,
                        ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 13,
                  color: palette.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Non-interactive "this actually shipped" marker for the carousel cards,
/// where small tap targets would fight with the drag gesture.
class PublishedBadge extends StatelessWidget {
  const PublishedBadge({required this.storeLinks, super.key});

  final List<StoreLink> storeLinks;

  @override
  Widget build(BuildContext context) {
    if (storeLinks.isEmpty) return const SizedBox.shrink();

    final palette = context.palette;
    final onPlay =
        storeLinks.any((link) => link.store == AppStoreKind.googlePlay);
    final onAppStore =
        storeLinks.any((link) => link.store == AppStoreKind.appStore);

    final label = switch ((onPlay, onAppStore)) {
      (true, true) => 'LIVE ON PLAY & APP STORE',
      (false, true) => 'LIVE ON THE APP STORE',
      _ => 'LIVE ON GOOGLE PLAY',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        color: palette.mint.withValues(alpha: 0.12),
        border: Border.all(color: palette.mint.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5,
            height: 5,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: palette.mint),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.mono(
                color: palette.mint,
                fontSize: 8.5,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
