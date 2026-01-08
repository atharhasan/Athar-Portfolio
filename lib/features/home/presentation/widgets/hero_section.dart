import 'package:flutter/material.dart';

import '../../../../core/utils/app_colors.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.isWide,
    required this.isMobile,
    required this.isTablet,
    required this.screenWidth,
  });

  final bool isWide;
  final bool isMobile;
  final bool isTablet;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    final spacing = isMobile ? 24.0 : 32.0;

    final content = <Widget>[
      Expanded(
        flex: 5,
        child: _HeroCopy(
          isMobile: isMobile,
          isTablet: isTablet,
        ),
      ),
      SizedBox(width: spacing),
      Expanded(
        flex: 5,
        child: _ProjectShowcase(
          isMobile: isMobile,
          isTablet: isTablet,
          screenWidth: screenWidth,
        ),
      ),
    ];

    return isWide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: content)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroCopy(
                isMobile: isMobile,
                isTablet: isTablet,
              ),
              SizedBox(height: spacing),
              _ProjectShowcase(
                isMobile: isMobile,
                isTablet: isTablet,
                screenWidth: screenWidth,
              ),
            ],
          );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.isMobile,
    required this.isTablet,
  });

  final bool isMobile;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    // Responsive font sizes
    final titleFontSize = isMobile ? 32.0 : (isTablet ? 40.0 : 48.0);
    final bodyFontSize = isMobile ? 14.0 : (isTablet ? 15.0 : 16.0);
    final spacing = isMobile ? 16.0 : 20.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Athar Hasan\'s Portfolio',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white70,
                fontSize: titleFontSize,
                letterSpacing: 0.5,
              ),
        ),
        SizedBox(height: spacing),
        Text(
          'Product-focused Flutter engineer crafting smooth, elegant experiences for web, mobile, and desktop.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white70,
                height: 1.5,
                fontSize: bodyFontSize,
              ),
        ),
      ],
    );
  }
}

class _ProjectShowcase extends StatelessWidget {
  const _ProjectShowcase({
    required this.isMobile,
    required this.isTablet,
    required this.screenWidth,
  });

  final bool isMobile;
  final bool isTablet;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    // Determine cards per row based on screen size
    // On web: use dynamic threshold; narrow (< 1400) = 3 cards, wide (>= 1400) = 4 cards
    // Mobile/Tablet: fixed at 3 cards
    final cardsPerRow = isMobile || isTablet ? 3 : (screenWidth < 1400 ? 3 : 4);

    // Calculate number of rows
    final totalCards = 6;
    final numRows = (totalCards / cardsPerRow).ceil();

    // Responsive dimensions for each row
    final rowHeight = isMobile ? 300.0 : (isTablet ? 350.0 : 400.0);
    final rowSpacing = isMobile ? 20.0 : (isTablet ? 30.0 : 40.0);

    // Total height based on rows (computed implicitly by layout)

    // Horizontal and vertical gaps between stacked cards within row
    final horizontalGap = isMobile ? 110.0 : (isTablet ? 120.0 : 150.0);
    final verticalGap = isMobile ? 25.0 : (isTablet ? 60.0 : 75.0);

    // Global vertical offset to gently drop all cards down
    // Tuned per breakpoint to preserve the overall composition.
    final stackVerticalOffset = isMobile ? 45.0 : (isTablet ? 190.0 : 205.0);

    return SizedBox(
      width: double.infinity,
      child: Column(
        children: List.generate(numRows, (rowIndex) {
          final startCardIndex = rowIndex * cardsPerRow;
          final endCardIndex =
              (startCardIndex + cardsPerRow).clamp(0, totalCards);
          final cardsInThisRow = endCardIndex - startCardIndex;

          // Apply extra bottom padding to the first row when we
          // drop cards down, so spacing stays natural.
          final rowOffset = (isMobile || isTablet) && numRows > 1
              ? (rowIndex == 0 ? stackVerticalOffset : 0.0)
              : stackVerticalOffset;

          return Padding(
            padding: EdgeInsets.only(
              bottom: rowIndex < numRows - 1
                  ? rowSpacing + (rowIndex == 0 ? rowOffset * 0.2 : 0)
                  : 0,
            ),
            child: SizedBox(
              height: rowHeight,
              width: double.infinity,
              child: Stack(
                clipBehavior: Clip.none,
                children: List.generate(cardsInThisRow, (cardIndex) {
                  final globalIndex = startCardIndex + cardIndex;

                  // Calculate position for diagonal cascade within row
                  double left = cardIndex * horizontalGap;
                  double bottom = (cardIndex * verticalGap) - rowOffset;

                  return Positioned(
                    left: left,
                    bottom: bottom,
                    child: _buildCard(
                      globalIndex,
                      isMobile: isMobile,
                      isTablet: isTablet,
                    ),
                  );
                }),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCard(int index,
      {required bool isMobile, required bool isTablet}) {
    final List<List<Color>> lightGradients = [
      [
        AppColors.coralTop.withOpacity(0.8),
        AppColors.coralBottom.withOpacity(0.4)
      ],
      [
        AppColors.tealTop.withOpacity(0.8),
        AppColors.tealBottom.withOpacity(0.4)
      ],
      [
        AppColors.coralTop.withOpacity(0.8),
        AppColors.coralBottom.withOpacity(0.4)
      ],
      [
        AppColors.tealTop.withOpacity(0.8),
        AppColors.tealBottom.withOpacity(0.4)
      ],
    ];

    return _ProjectCard(
      title: index % 2 == 0 ? 'PROJECT ALPHA' : 'PROJECT BETA',
      gradient: lightGradients[index % lightGradients.length],
      isMobile: isMobile,
      isTablet: isTablet,
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.title,
    required this.gradient,
    required this.isMobile,
    required this.isTablet,
  });

  final String title;
  final List<Color> gradient;
  final bool isMobile;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    // Responsive card dimensions\n
    final cardWidth = isMobile ? 130.0 : (isTablet ? 155.0 : 170.0);
    final cardHeight = isMobile ? 240.0 : (isTablet ? 270.0 : 300.0);

    // Responsive font sizes
    final titleFontSize = isMobile ? 10.0 : 12.0;
    final buttonFontSize = isMobile ? 8.0 : 10.0;

    // Responsive padding
    final topPadding = isMobile ? 16.0 : 20.0;
    final buttonMargin = isMobile ? 10.0 : 12.0;
    final buttonPadding = isMobile ? 10.0 : 12.0;

    // Responsive border radius
    final borderRadius = isMobile ? 18.0 : 24.0;
    final buttonBorderRadius = isMobile ? 12.0 : 15.0;

    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateX(0.1)
        ..rotateY(-0.45)
        ..setEntry(1, 0, 0.12),
      child: Container(
        width: cardWidth,
        height: cardHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 25,
              offset: const Offset(-10, 15),
            ),
          ],
        ),
        child: Column(
          children: [
            SizedBox(height: topPadding),
            Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: titleFontSize,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            Container(
              margin: EdgeInsets.all(buttonMargin),
              padding: EdgeInsets.symmetric(vertical: buttonPadding),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(buttonBorderRadius),
              ),
              child: Text(
                'VIEW CASE STUDY',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: buttonFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
