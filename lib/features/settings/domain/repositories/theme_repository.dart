import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';

abstract interface class ThemeRepository {
  Future<ApiResult<AppThemeMode>> getThemeMode();

  Future<ApiResult<void>> saveThemeMode(AppThemeMode mode);
}
