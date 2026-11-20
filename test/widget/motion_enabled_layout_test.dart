import 'dart:async';
import 'dart:io';

import 'package:athar_portfolio/core/constants/app_assets.dart';
import 'package:athar_portfolio/core/di/injection_container.dart';
import 'package:athar_portfolio/core/theme/app_theme.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/experience.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_cubit.dart';
import 'package:athar_portfolio/features/portfolio/presentation/pages/portfolio_page.dart';
import 'package:athar_portfolio/features/portfolio/presentation/widgets/sections/experience_section.dart';
import 'package:athar_portfolio/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_asset_bundle.dart';

/// The rest of the widget tests force reduced motion so `pumpAndSettle` can
/// return. That also skips every hover/tilt wrapper — which is how a
/// `LayoutBuilder` inside `HoverTilt` once reached production and broke the
/// timeline's `IntrinsicHeight`. These tests run with motion ON.
void main() {
  const experiences = <Experience>[
    Experience(
      role: 'Senior Mobile Developer',
      company: '8Com Limited',
      location: 'United Kingdom (Remote)',
      period: 'Feb 2026 — Present',
      isCurrent: true,
      highlights: <String>['Led two Flutter apps to store release'],
      tech: <String>['Flutter', 'Agora'],
    ),
    Experience(
      role: 'Flutter Developer',
      company: 'SalamDev',
      location: 'Canada (Remote)',
      period: 'Apr 2024 — Mar 2025',
      isCurrent: false,
      highlights: <String>['Built live tracking for a transport platform'],
      tech: <String>['Flutter', 'SignalR'],
    ),
  ];

  // Real file I/O cannot happen inside a `testWidgets` body: the body runs in
  // a fake-async zone where the read never completes.
  late String portfolioJson;

  setUpAll(() async {
    portfolioJson = await File(AppAssets.portfolioData).readAsString();
  });

  void useSurface(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget timelineHarness() {
    return MaterialApp(
      theme: AppTheme.dark(),
      home: const Scaffold(
        body: SingleChildScrollView(
          child: ExperienceSection(experiences: experiences),
        ),
      ),
    );
  }

  testWidgets('experience timeline lays out on desktop with motion enabled', (tester) async {
    useSurface(tester, const Size(1440, 900));

    await tester.pumpWidget(timelineHarness());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('8Com Limited'), findsOneWidget);
  });

  testWidgets('experience timeline lays out on mobile with motion enabled', (tester) async {
    useSurface(tester, const Size(390, 844));

    await tester.pumpWidget(timelineHarness());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('the whole page renders with every animation running', (tester) async {
    useSurface(tester, const Size(1440, 900));

    SharedPreferences.setMockInitialValues(<String, Object>{});
    await resetDependencies();
    await configureDependencies(
      preferences: await SharedPreferences.getInstance(),
      assetBundle: FakeAssetBundle(<String, String>{
        AppAssets.portfolioData: portfolioJson,
      }),
      isWebPlatform: false,
    );
    addTearDown(resetDependencies);

    final cubit = sl<PortfolioCubit>();
    addTearDown(cubit.close);
    unawaited(cubit.load());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<PortfolioCubit>.value(value: cubit),
            BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()),
          ],
          child: const PortfolioPage(),
        ),
      ),
    );

    // Ambient loops never settle, so advance frames by hand instead.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);

    // Tear the tree down so repeating tickers and timers stop before the test
    // framework checks for pending work.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
