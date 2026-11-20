import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

/// Loads the full portfolio content.
class GetPortfolio {
  const GetPortfolio(this._repository);

  final PortfolioRepository _repository;

  Future<ApiResult<Portfolio>> call() => _repository.getPortfolio();
}
