import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/portfolio/domain/entities/portfolio.dart';
import 'package:athar_portfolio/features/portfolio/domain/usecases/get_portfolio.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the page's content lifecycle. Depends on a use case only — never on a
/// repository or data source (CLAUDE.md §B.1).
class PortfolioCubit extends Cubit<PortfolioState> {
  PortfolioCubit({required GetPortfolio getPortfolio})
      : _getPortfolio = getPortfolio,
        super(const PortfolioInitial());

  final GetPortfolio _getPortfolio;

  Future<void> load() async {
    emit(const PortfolioLoading());

    final result = await _getPortfolio();

    switch (result) {
      case Success<Portfolio>(:final data):
        emit(PortfolioLoaded(data));
      case Failed<Portfolio>(:final failure):
        emit(PortfolioError(failure.userMessage));
    }
  }
}
