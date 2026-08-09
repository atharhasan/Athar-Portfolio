import 'package:athar_portfolio/core/theme/app_palette.dart';
import 'package:flutter/material.dart';

/// Paints text with the brand cyan → violet → magenta sweep.
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    this.style,
    this.gradient,
    this.textAlign,
    this.maxLines,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final Gradient? gradient;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final shader = gradient ?? context.palette.brandGradient;

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => shader.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      ),
    );
  }
}
