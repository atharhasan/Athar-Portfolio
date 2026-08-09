import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/settings/data/datasources/theme_local_data_source.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/repositories/theme_repository.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl({required ThemeLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  final ThemeLocalDataSource _localDataSource;

  @override
  Future<ApiResult<AppThemeMode>> getThemeMode() async {
    try {
      final stored = await _localDataSource.readThemeMode();
      return Success<AppThemeMode>(AppThemeMode.fromStorage(stored));
    } on CacheException catch (error) {
      return Failed<AppThemeMode>(CacheFailure(error.message));
    } catch (error) {
      return Failed<AppThemeMode>(UnknownFailure(error.toString()));
    }
  }

  @override
  Future<ApiResult<void>> saveThemeMode(AppThemeMode mode) async {
    try {
      await _localDataSource.writeThemeMode(mode.storageKey);
      return const Success<void>(null);
    } on CacheException catch (error) {
      return Failed<void>(CacheFailure(error.message));
    } catch (error) {
      return Failed<void>(UnknownFailure(error.toString()));
    }
  }
}
