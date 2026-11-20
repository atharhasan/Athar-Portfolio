import 'dart:ui' as ui;

import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/core/widgets/gradient_button.dart';
import 'package:athar_portfolio/core/widgets/gradient_text.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/nav/portfolio_section.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:athar_portfolio/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Frosted top bar: turns solid on scroll, tracks the active section, and
/// carries the theme toggle plus the primary CTA.
class TopNavBar extends StatelessWidget {
  const TopNavBar({
    required this.initials,
    required this.name,
    required this.scrollOffset,
    required this.activeSection,
    required this.onSectionSelected,
    super.key,
  });

  final String initials;
  final String name;
  final ValueListenable<double> scrollOffset;
  final ValueListenable<PortfolioSection> activeSection;
  final ValueChanged<PortfolioSection> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ValueListenableBuilder<double>(
      valueListenable: scrollOffset,
      builder: (context, offset, child) {
        final condensed = offset > 24;
        return ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: condensed ? 18 : 0,
              sigmaY: condensed ? 18 : 0,
            ),
            child: AnimatedContainer(
              duration: AppDurations.medium,
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: condensed
                    ? palette.canvasTop.withValues(alpha: 0.72)
                    : Colors.transparent,
                border: Border(
                  bottom: BorderSide(
                    color: condensed ? palette.glassBorder : Colors.transparent,
                  ),
                ),
              ),
              child: child,
            ),
          ),
        );
      },
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: AppSpacing.navBarHeight,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.pageGutter),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Row(
                  children: <Widget>[
                    _NavLogo(
                      initials: initials,
                      name: name,
                      onTap: () => onSectionSelected(PortfolioSection.home),
                    ),
                    if (context.isDesktop)
                      // Scales the link row down rather than overflowing when
                      // the window is only just wide enough for it.
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: ValueListenableBuilder<PortfolioSection>(
                            valueListenable: activeSection,
                            builder: (context, active, _) {
                              return Row(
                                children: <Widget>[
                                  for (final section
                                      in PortfolioSection.navItems)
                                    _NavLink(
                                      section: section,
                                      isActive: active == section,
                                      onTap: () => onSectionSelected(section),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: AppSpacing.sm),
                    const _ThemeToggle(),
                    if (context.isDesktop) ...<Widget>[
                      const SizedBox(width: AppSpacing.md),
                      GradientButton(
                        label: 'Hire me',
                        icon: Icons.bolt_rounded,
                        onPressed: () =>
                            onSectionSelected(PortfolioSection.contact),
                      ),
                    ] else ...<Widget>[
                      const SizedBox(width: AppSpacing.xs),
                      _MobileMenuButton(onSectionSelected: onSectionSelected),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLogo extends StatelessWidget {
  const _NavLogo({
    required this.initials,
    required this.name,
    required this.onTap,
  });

  final String initials;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                gradient: palette.brandGradient,
              ),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: AppTextStyles.mono(
                  color: context.isDarkMode
                      ? const Color(0xFF21172F)
                      : Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (!context.isMobile) ...<Widget>[
              const SizedBox(width: AppSpacing.sm + 2),
              GradientText(
                name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.section,
    required this.isActive,
    required this.onTap,
  });

  final PortfolioSection section;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final highlighted = widget.isActive || _hovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + 2,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedDefaultTextStyle(
                duration: AppDurations.fast,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: highlighted
                          ? palette.textPrimary
                          : palette.textSecondary,
                      fontWeight:
                          widget.isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                child: Text(widget.section.label),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: AppDurations.fast,
                curve: Curves.easeOut,
                height: 2,
                width: highlighted ? 20 : 0,
                decoration: BoxDecoration(
                  gradient: palette.brandGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    // Rebuilds only this button when the theme changes.
    return BlocBuilder<ThemeCubit, AppThemeMode>(
      builder: (context, mode) {
        final isDark = mode == AppThemeMode.dark;
        return Tooltip(
          message: isDark ? 'Switch to light' : 'Switch to dark',
          child: IconButton(
            onPressed: () => context.read<ThemeCubit>().toggle(),
            style: IconButton.styleFrom(
              backgroundColor: palette.glassFill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                side: BorderSide(color: palette.glassBorder),
              ),
            ),
            icon: AnimatedSwitcher(
              duration: AppDurations.medium,
              transitionBuilder: (child, animation) => RotationTransition(
                turns: Tween<double>(begin: 0.6, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                key: ValueKey<bool>(isDark),
                size: 20,
                color: isDark ? palette.cyan : palette.violet,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MobileMenuButton extends StatelessWidget {
  const _MobileMenuButton({required this.onSectionSelected});

  final ValueChanged<PortfolioSection> onSectionSelected;

  Future<void> _openMenu(BuildContext context) async {
    final palette = context.palette;

    final selected = await showModalBottomSheet<PortfolioSection>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXl),
          ),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              decoration: BoxDecoration(
                color: palette.canvasBottom.withValues(alpha: 0.92),
                border: Border(top: BorderSide(color: palette.glassBorder)),
              ),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: palette.glassBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    for (final section in PortfolioSection.navItems)
                      ListTile(
                        title: Text(
                          section.label,
                          style: Theme.of(sheetContext).textTheme.titleMedium,
                        ),
                        trailing: Icon(
                          Icons.arrow_outward_rounded,
                          size: 18,
                          color: palette.cyan,
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(section),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (selected != null) onSectionSelected(selected);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IconButton(
      onPressed: () => _openMenu(context),
      style: IconButton.styleFrom(
        backgroundColor: palette.glassFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          side: BorderSide(color: palette.glassBorder),
        ),
      ),
      icon: Icon(Icons.menu_rounded, size: 20, color: palette.textPrimary),
    );
  }
}
