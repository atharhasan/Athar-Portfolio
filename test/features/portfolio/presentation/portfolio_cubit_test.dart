import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/domain/usecases/get_portfolio.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_cubit.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fixtures/portfolio_fixtures.dart';

class _MockGetPortfolio extends Mock implements GetPortfolio {}

void main() {
  late _MockGetPortfolio getPortfolio;
  late Portfolio portfolio;

  setUp(() {
    getPortfolio = _MockGetPortfolio();
    portfolio = buildPortfolioFixture();
  });

  blocTest<PortfolioCubit, PortfolioState>(
    'emits [loading, loaded] when the use case succeeds',
    setUp: () {
      when(() => getPortfolio())
          .thenAnswer((_) async => Success<Portfolio>(portfolio));
    },
    build: () => PortfolioCubit(getPortfolio: getPortfolio),
    act: (cubit) => cubit.load(),
    expect: () => <PortfolioState>[
      const PortfolioLoading(),
      PortfolioLoaded(portfolio),
    ],
  );

  blocTest<PortfolioCubit, PortfolioState>(
    'emits [loading, error] with the failure message when the use case fails',
    setUp: () {
      when(() => getPortfolio()).thenAnswer(
        (_) async => const Failed<Portfolio>(AssetLoadFailure('missing')),
      );
    },
    build: () => PortfolioCubit(getPortfolio: getPortfolio),
    act: (cubit) => cubit.load(),
    expect: () => <PortfolioState>[
      const PortfolioLoading(),
      PortfolioError(const AssetLoadFailure('missing').userMessage),
    ],
  );
}
