import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';

abstract interface class PortfolioRepository {
  Future<ApiResult<Portfolio>> getPortfolio();
}
