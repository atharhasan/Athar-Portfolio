import 'package:athar_portfolio/core/animations/scroll_reveal.dart';
import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Shared frame for every page section: numbered eyebrow, quiet rule,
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
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              RevealOnScroll(
                child: Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        '0${index + 1}  /  ${title.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.mono(
                          color: palette.cyan,
                          fontSize: 11,
                          letterSpacing: 1.8,
                        ),
                      ),
                    ),
                    if (!context.isMobile) ...<Widget>[
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Container(height: 1, color: palette.glassBorder),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              RevealOnScroll(
                delay: const Duration(milliseconds: 60),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: context.responsive<TextStyle?>(
                          mobile: textTheme.displaySmall
                              ?.copyWith(fontSize: 39, letterSpacing: -1.5),
                          tablet:
                              textTheme.displayMedium?.copyWith(fontSize: 52),
                          desktop:
                              textTheme.displayMedium?.copyWith(fontSize: 62),
                        ),
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                RevealOnScroll(
                  delay: const Duration(milliseconds: 100),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Text(subtitle!, style: textTheme.bodyLarge),
                  ),
                ),
              ],
              SizedBox(
                height: context.responsive<double>(
                  mobile: AppSpacing.xl,
                  desktop: AppSpacing.xxl,
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
