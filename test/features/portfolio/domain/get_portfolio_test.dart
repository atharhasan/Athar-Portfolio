import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:athar_portfolio/features/portfolio/domain/usecases/get_portfolio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fixtures/portfolio_fixtures.dart';

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

void main() {
  late _MockPortfolioRepository repository;
  late GetPortfolio getPortfolio;

  setUp(() {
    repository = _MockPortfolioRepository();
    getPortfolio = GetPortfolio(repository);
  });

  test('forwards the repository success untouched', () async {
    final portfolio = buildPortfolioFixture();
    when(() => repository.getPortfolio())
        .thenAnswer((_) async => Success<Portfolio>(portfolio));

    final result = await getPortfolio();

    expect(result, isA<Success<Portfolio>>());
    expect((result as Success<Portfolio>).data, same(portfolio));
  });

  test('forwards the repository failure untouched', () async {
    when(() => repository.getPortfolio()).thenAnswer(
      (_) async => const Failed<Portfolio>(DataParsingFailure('bad shape')),
    );

    final result = await getPortfolio();

    expect((result as Failed<Portfolio>).failure, isA<DataParsingFailure>());
  });
}
