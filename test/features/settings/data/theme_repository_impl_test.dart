import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/settings/data/datasources/theme_local_data_source.dart';
import 'package:athar_portfolio/features/settings/data/repositories/theme_repository_impl.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockThemeLocalDataSource extends Mock implements ThemeLocalDataSource {}

void main() {
  late _MockThemeLocalDataSource dataSource;
  late ThemeRepositoryImpl repository;

  setUp(() {
    dataSource = _MockThemeLocalDataSource();
    repository = ThemeRepositoryImpl(localDataSource: dataSource);
  });

  test('reads the stored mode', () async {
    when(() => dataSource.readThemeMode()).thenAnswer((_) async => 'light');

    final result = await repository.getThemeMode();

    expect((result as Success<AppThemeMode>).data, AppThemeMode.light);
  });

  test('defaults to dark for a first-time visitor', () async {
    when(() => dataSource.readThemeMode()).thenAnswer((_) async => null);

    final result = await repository.getThemeMode();

    expect((result as Success<AppThemeMode>).data, AppThemeMode.dark);
  });

  test('defaults to dark when the stored value is unrecognised', () async {
    when(() => dataSource.readThemeMode()).thenAnswer((_) async => 'sepia');

    final result = await repository.getThemeMode();

    expect((result as Success<AppThemeMode>).data, AppThemeMode.dark);
  });

  test('maps a storage read error to CacheFailure', () async {
    when(() => dataSource.readThemeMode())
        .thenThrow(const CacheException('storage unavailable'));

    final result = await repository.getThemeMode();

    expect((result as Failed<AppThemeMode>).failure, isA<CacheFailure>());
  });

  test('writes the mode under its storage key', () async {
    when(() => dataSource.writeThemeMode(any())).thenAnswer((_) async {});

    final result = await repository.saveThemeMode(AppThemeMode.light);

    expect(result, isA<Success<void>>());
    verify(() => dataSource.writeThemeMode('light')).called(1);
  });

  test('maps a storage write error to CacheFailure', () async {
    when(() => dataSource.writeThemeMode(any()))
        .thenThrow(const CacheException('disk full'));

    final result = await repository.saveThemeMode(AppThemeMode.light);

    expect((result as Failed<void>).failure, isA<CacheFailure>());
  });
}
