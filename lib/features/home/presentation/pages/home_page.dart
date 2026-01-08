import 'package:flutter/material.dart';

import 'package:athar_portfolio/core/utils/app_colors.dart';

import '../widgets/hero_section.dart';
import '../widgets/nav_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.deepBlue.withOpacity(0.45),
                    Colors.transparent,
                    AppColors.softWhite.withOpacity(0.08),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final isWide = width > 980;
                final isTablet = width > 600 && width <= 980;
                final isMobile = width <= 600;

                // Responsive padding
                final horizontalPadding =
                    isMobile ? 16.0 : (isTablet ? 24.0 : 32.0);
                final verticalPadding = isMobile ? 16.0 : 24.0;

                // Responsive spacing
                final navSpacing = isMobile ? 24.0 : (isTablet ? 36.0 : 48.0);
                final bottomSpacing =
                    isMobile ? 40.0 : (isTablet ? 60.0 : 80.0);

                // Ensure background covers the full viewport on short content
                final minHeight = MediaQuery.of(context).size.height;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NavBar(
                          isWide: isWide,
                          isMobile: isMobile,
                          screenWidth: width,
                        ),
                        SizedBox(height: navSpacing),
                        HeroSection(
                          isWide: isWide,
                          isMobile: isMobile,
                          isTablet: isTablet,
                          screenWidth: width,
                        ),
                        SizedBox(height: bottomSpacing),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
