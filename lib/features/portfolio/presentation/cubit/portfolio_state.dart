import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';

sealed class PortfolioState {
  const PortfolioState();
}

final class PortfolioInitial extends PortfolioState {
  const PortfolioInitial();

  @override
  bool operator ==(Object other) => other is PortfolioInitial;

  @override
  int get hashCode => (PortfolioInitial).hashCode;
}

final class PortfolioLoading extends PortfolioState {
  const PortfolioLoading();

  @override
  bool operator ==(Object other) => other is PortfolioLoading;

  @override
  int get hashCode => (PortfolioLoading).hashCode;
}

final class PortfolioLoaded extends PortfolioState {
  const PortfolioLoaded(this.portfolio);

  final Portfolio portfolio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioLoaded && identical(other.portfolio, portfolio));

  @override
  int get hashCode => Object.hash(PortfolioLoaded, identityHashCode(portfolio));
}

final class PortfolioError extends PortfolioState {
  const PortfolioError(this.message);

  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is PortfolioError && other.message == message);

  @override
  int get hashCode => Object.hash(PortfolioError, message);
}
