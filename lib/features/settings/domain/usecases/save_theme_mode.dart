import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/repositories/theme_repository.dart';

class SaveThemeMode {
  const SaveThemeMode(this._repository);

  final ThemeRepository _repository;

  Future<ApiResult<void>> call(AppThemeMode mode) => _repository.saveThemeMode(mode);
}
