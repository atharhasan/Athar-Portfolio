import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/di/injection_container.dart';
import 'package:athar_portfolio/core/theme/app_theme.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_cubit.dart';
import 'package:athar_portfolio/features/portfolio/presentation/pages/portfolio_page.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:athar_portfolio/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:athar_portfolio/features/settings/presentation/theme_mode_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()..load()),
        BlocProvider<PortfolioCubit>(create: (_) => sl<PortfolioCubit>()..load()),
      ],
      // Only the MaterialApp depends on the theme, so the builder sits here
      // rather than around the page tree.
      child: BlocBuilder<ThemeCubit, AppThemeMode>(
        builder: (context, mode) {
          return MaterialApp(
            title: 'Athar Hasan — Senior Flutter Developer',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode.materialMode,
            builder: (context, child) => MotionScope(child: child ?? const SizedBox.shrink()),
            home: const PortfolioPage(),
          );
        },
      ),
    );
  }
}
