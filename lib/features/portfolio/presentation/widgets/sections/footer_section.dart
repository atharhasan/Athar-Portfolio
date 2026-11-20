import 'package:athar_portfolio/core/constants/app_spacing.dart';
import 'package:athar_portfolio/core/responsive/responsive_extensions.dart';
import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:athar_portfolio/core/theme/app_text_styles.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/profile.dart';
import 'package:flutter/material.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({required this.profile, super.key});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final year = DateTime.now().year;

    final left = Text(
      '© $year ${profile.name}',
      style: AppTextStyles.mono(color: palette.textMuted, fontSize: 11),
    );

    final right = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.flutter_dash_rounded, size: 16, color: palette.cyan),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            'Designed & built in Flutter — web and Android from one codebase',
            style: AppTextStyles.mono(color: palette.textMuted, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        context.pageGutter,
        AppSpacing.xl,
        context.pageGutter,
        AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.glassBorder)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: context.isDesktop
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[left, right],
                )
              : Column(
                  children: <Widget>[
                    right,
                    const SizedBox(height: AppSpacing.md),
                    left,
                  ],
                ),
        ),
      ),
    );
  }
}
