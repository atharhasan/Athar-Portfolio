import 'package:athar_portfolio/core/error/failures.dart';
import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/usecases/get_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/usecases/save_theme_mode.dart';
import 'package:athar_portfolio/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetThemeMode extends Mock implements GetThemeMode {}

class _MockSaveThemeMode extends Mock implements SaveThemeMode {}

void main() {
  late _MockGetThemeMode getThemeMode;
  late _MockSaveThemeMode saveThemeMode;

  setUpAll(() => registerFallbackValue(AppThemeMode.dark));

  setUp(() {
    getThemeMode = _MockGetThemeMode();
    saveThemeMode = _MockSaveThemeMode();
    when(() => saveThemeMode(any())).thenAnswer((_) async => const Success<void>(null));
  });

  ThemeCubit build() => ThemeCubit(
        getThemeMode: getThemeMode,
        saveThemeMode: saveThemeMode,
      );

  blocTest<ThemeCubit, AppThemeMode>(
    'applies the stored preference on load',
    setUp: () {
      when(() => getThemeMode())
          .thenAnswer((_) async => const Success<AppThemeMode>(AppThemeMode.light));
    },
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => <AppThemeMode>[AppThemeMode.light],
  );

  blocTest<ThemeCubit, AppThemeMode>(
    'keeps the dark default when the preference cannot be read',
    setUp: () {
      when(() => getThemeMode()).thenAnswer(
        (_) async => const Failed<AppThemeMode>(CacheFailure('unavailable')),
      );
    },
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => <AppThemeMode>[],
  );

  blocTest<ThemeCubit, AppThemeMode>(
    'toggle switches to light and persists the choice',
    build: build,
    act: (cubit) => cubit.toggle(),
    expect: () => <AppThemeMode>[AppThemeMode.light],
    verify: (_) => verify(() => saveThemeMode(AppThemeMode.light)).called(1),
  );

  blocTest<ThemeCubit, AppThemeMode>(
    'selecting the current mode is a no-op',
    build: build,
    act: (cubit) => cubit.select(AppThemeMode.dark),
    expect: () => <AppThemeMode>[],
    verify: (_) => verifyNever(() => saveThemeMode(any())),
  );
}
