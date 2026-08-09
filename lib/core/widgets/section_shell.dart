import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Shared frame for every page section: numbered eyebrow, gradient rule,
/// title, optional subtitle, then the section body — all width-capped and
/// gutter-padded for the active breakpoint.
class SectionShell extends StatelessWidget {
  const SectionShell({
    required this.index,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    super.key,
  });

  /// Zero-based; rendered as `01`, `02`, …
  final int index;
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.pageGutter),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              RevealOnScroll(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      (index + 1).toString().padLeft(2, '0'),
                      style: AppTextStyles.mono(color: palette.cyan, fontSize: 13),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        title,
                        style: context.responsive<TextStyle?>(
                          mobile: textTheme.headlineSmall,
                          tablet: textTheme.headlineMedium,
                          desktop: textTheme.headlineLarge,
                        ),
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              RevealOnScroll(
                delay: const Duration(milliseconds: 60),
                child: Container(
                  height: 2,
                  width: context.responsive<double>(mobile: 96, tablet: 140),
                  decoration: BoxDecoration(
                    gradient: palette.brandGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                RevealOnScroll(
                  delay: const Duration(milliseconds: 100),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Text(subtitle!, style: textTheme.bodyLarge),
                  ),
                ),
              ],
              SizedBox(height: context.responsive<double>(mobile: AppSpacing.xl, desktop: AppSpacing.xxl)),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
