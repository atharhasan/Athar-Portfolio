import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/repositories/theme_repository.dart';

class GetThemeMode {
  const GetThemeMode(this._repository);

  final ThemeRepository _repository;

  Future<ApiResult<AppThemeMode>> call() => _repository.getThemeMode();
}
