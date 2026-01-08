import 'package:flutter/material.dart';

import 'package:athar_portfolio/core/utils/app_colors.dart';
import 'package:athar_portfolio/features/home/presentation/pages/home_page.dart' hide AppColors;

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Creations',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.tealTop,
          background: AppColors.softWhite,
          surface: AppColors.softWhite,
        ),
        textTheme: ThemeData.light().textTheme.copyWith(
              displayLarge: const TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
              titleLarge: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
              bodyMedium: const TextStyle(
                color: Colors.black87,
              ),
            ),
      ),
      home: const HomePage(),
    );
  }
}
