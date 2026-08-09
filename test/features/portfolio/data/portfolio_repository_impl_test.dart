import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/data/datasources/portfolio_local_data_source.dart';
import 'package:athar_portfolio/features/portfolio/data/models/portfolio_model.dart';
import 'package:athar_portfolio/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fixtures/portfolio_fixtures.dart';

class _MockLocalDataSource extends Mock implements PortfolioLocalDataSource {}

void main() {
  late _MockLocalDataSource dataSource;
  late PortfolioRepositoryImpl repository;

  setUp(() {
    dataSource = _MockLocalDataSource();
    repository = PortfolioRepositoryImpl(localDataSource: dataSource);
  });

  test('returns Success with the loaded portfolio', () async {
    final model = PortfolioModel(
      profile: buildFixtureProfile(),
      stats: const [],
      experiences: const [],
      projects: const [],
      skillGroups: const [],
      credentials: const [],
      education: const [],
      contactChannels: const [],
    );
    when(() => dataSource.loadPortfolio()).thenAnswer((_) async => model);

    final result = await repository.getPortfolio();

    expect(result, isA<Success<Portfolio>>());
    expect((result as Success<Portfolio>).data.profile.name, 'Athar Hasan Hosny');
  });

  test('maps AssetException to AssetLoadFailure', () async {
    when(() => dataSource.loadPortfolio())
        .thenThrow(const AssetException('missing asset'));

    final result = await repository.getPortfolio();

    expect(result, isA<Failed<Portfolio>>());
    expect((result as Failed<Portfolio>).failure, isA<AssetLoadFailure>());
  });

  test('maps ParsingException to DataParsingFailure', () async {
    when(() => dataSource.loadPortfolio())
        .thenThrow(const ParsingException('bad shape'));

    final result = await repository.getPortfolio();

    expect((result as Failed<Portfolio>).failure, isA<DataParsingFailure>());
  });

  test('maps an unexpected error to UnknownFailure', () async {
    when(() => dataSource.loadPortfolio()).thenThrow(StateError('boom'));

    final result = await repository.getPortfolio();

    expect((result as Failed<Portfolio>).failure, isA<UnknownFailure>());
  });
}
