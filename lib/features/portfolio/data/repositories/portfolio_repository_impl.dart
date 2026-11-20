import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/data/datasources/portfolio_local_data_source.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

/// The boundary where exceptions stop and typed failures begin.
class PortfolioRepositoryImpl implements PortfolioRepository {
  const PortfolioRepositoryImpl({required PortfolioLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  final PortfolioLocalDataSource _localDataSource;

  @override
  Future<ApiResult<Portfolio>> getPortfolio() async {
    try {
      final portfolio = await _localDataSource.loadPortfolio();
      return Success<Portfolio>(portfolio);
    } on AssetException catch (error) {
      return Failed<Portfolio>(AssetLoadFailure(error.message));
    } on ParsingException catch (error) {
      return Failed<Portfolio>(DataParsingFailure(error.message));
    } catch (error) {
      return Failed<Portfolio>(UnknownFailure(error.toString()));
    }
  }
}
