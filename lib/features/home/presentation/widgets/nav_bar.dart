import 'package:flutter/material.dart';

import '../../../../core/utils/app_colors.dart';

class NavBar extends StatelessWidget {
  const NavBar({
    required this.isWide,
    required this.isMobile,
    required this.screenWidth,
  });

  final bool isWide;
  final bool isMobile;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    // Responsive button spacing
    final buttonSpacing = isMobile ? 8.0 : 12.0;

    // Responsive button padding
    final buttonHorizontalPadding = isMobile ? 12.0 : 18.0;
    final buttonVerticalPadding = isMobile ? 10.0 : 12.0;

    // Responsive font size
    final fontSize = isMobile ? 13.0 : 14.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Spacer(),
        if (isWide)
          Row(
            children: [
              _NavButton(label: 'About', isMobile: isMobile),
              SizedBox(width: buttonSpacing),
              _NavButton(label: 'Skills', isMobile: isMobile),
              SizedBox(width: buttonSpacing),
              _NavButton(label: 'Projects', isMobile: isMobile),
              SizedBox(width: buttonSpacing),
              _NavButton(label: 'Contact', isMobile: isMobile),
            ],
          )
        else
          Row(
            children: [
              _NavButton(label: 'Menu', isMobile: isMobile),
            ],
          ),
        SizedBox(width: buttonSpacing),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.softWhite.withOpacity(0.92),
            foregroundColor: AppColors.deepBlue,
            shape: const StadiumBorder(),
            padding: EdgeInsets.symmetric(
              horizontal: buttonHorizontalPadding,
              vertical: buttonVerticalPadding,
            ),
            elevation: 0,
          ),
          onPressed: () {},
          child: Text(
            'View CV',
            style: TextStyle(fontSize: fontSize),
          ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.label, required this.isMobile});

  final String label;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = isMobile ? 10.0 : 14.0;
    final verticalPadding = isMobile ? 8.0 : 10.0;
    final fontSize = isMobile ? 11.0 : 12.0;

    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        shape: const StadiumBorder(side: BorderSide(color: Colors.white30)),
      ),
      onPressed: () {},
      child: Text(
        label.toUpperCase(),
        style: TextStyle(fontSize: fontSize),
      ),
    );
  }
}
