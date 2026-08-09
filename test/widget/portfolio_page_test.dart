import 'dart:async';
import 'dart:io';

import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_assets.dart';
import 'package:athar_portfolio/core/di/injection_container.dart';
import 'package:athar_portfolio/core/theme/app_theme.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/domain/usecases/get_portfolio.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_cubit.dart';
import 'package:athar_portfolio/features/portfolio/presentation/pages/portfolio_page.dart';
import 'package:athar_portfolio/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/portfolio_fixtures.dart';
import '../helpers/fake_asset_bundle.dart';

class _MockGetPortfolio extends Mock implements GetPortfolio {}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await resetDependencies();
    await configureDependencies(
      preferences: await SharedPreferences.getInstance(),
      assetBundle: FakeAssetBundle(<String, String>{
        AppAssets.portfolioData: await File(AppAssets.portfolioData).readAsString(),
      }),
      isWebPlatform: false,
    );
  });

  tearDown(resetDependencies);

  void useSurface(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Motion is forced off: ambient loops would never let `pumpAndSettle`
  /// return, and layout is what these tests are about.
  Widget harness(PortfolioCubit cubit) {
    return MaterialApp(
      theme: AppTheme.dark(),
      home: MotionConfig(
        reduced: true,
        child: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<PortfolioCubit>.value(value: cubit),
            BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()),
          ],
          child: const PortfolioPage(),
        ),
      ),
    );
  }

  testWidgets('renders every section from the shipped content', (tester) async {
    useSurface(tester, const Size(1440, 1400));

    final cubit = sl<PortfolioCubit>();
    addTearDown(cubit.close);

    unawaited(cubit.load());
    await tester.pumpWidget(harness(cubit));
    await tester.pumpAndSettle();

    expect(find.text('About me'), findsOneWidget);
    expect(find.text('Experience'), findsWidgets);
    expect(find.text('Projects'), findsWidgets);
    expect(find.text('Skills'), findsWidgets);
    expect(find.text('Credentials'), findsWidgets);
    expect(find.text("Let's build something"), findsOneWidget);
    expect(find.text('Athar Hasan Hosny'), findsOneWidget);
  });

  testWidgets('shows the loading view until the content arrives', (tester) async {
    useSurface(tester, const Size(1440, 1400));

    // A completer keeps the load pending, so the loading frame is not a race.
    final completer = Completer<ApiResult<Portfolio>>();
    final getPortfolio = _MockGetPortfolio();
    when(() => getPortfolio()).thenAnswer((_) => completer.future);

    final cubit = PortfolioCubit(getPortfolio: getPortfolio);
    addTearDown(cubit.close);

    unawaited(cubit.load());
    await tester.pumpWidget(harness(cubit));
    await tester.pump();

    expect(find.text('Loading portfolio…'), findsOneWidget);

    completer.complete(Success<Portfolio>(buildPortfolioFixture()));
    await tester.pumpAndSettle();

    expect(find.text('Loading portfolio…'), findsNothing);
    expect(find.text('About me'), findsOneWidget);
  });

  testWidgets('renders the mobile layout without layout errors', (tester) async {
    useSurface(tester, const Size(390, 844));

    final cubit = sl<PortfolioCubit>();
    addTearDown(cubit.close);

    unawaited(cubit.load());
    await tester.pumpWidget(harness(cubit));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('About me'), findsOneWidget);
  });
}
