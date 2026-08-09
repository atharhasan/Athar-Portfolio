import 'package:athar_portfolio/features/contact/data/datasources/cv_asset_data_source.dart';
import 'package:athar_portfolio/features/contact/data/datasources/link_launcher_data_source.dart';
import 'package:athar_portfolio/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:athar_portfolio/features/contact/domain/repositories/contact_repository.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/check_cv_availability.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/open_cv.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/open_external_link.dart';
import 'package:athar_portfolio/features/contact/domain/usecases/send_contact_message.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_form_cubit.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/contact_links_cubit.dart';
import 'package:athar_portfolio/features/contact/presentation/cubit/cv_cubit.dart';
import 'package:athar_portfolio/features/portfolio/data/datasources/portfolio_local_data_source.dart';
import 'package:athar_portfolio/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:athar_portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:athar_portfolio/features/portfolio/domain/usecases/get_portfolio.dart';
import 'package:athar_portfolio/features/portfolio/presentation/cubit/portfolio_cubit.dart';
import 'package:athar_portfolio/features/settings/data/datasources/theme_local_data_source.dart';
import 'package:athar_portfolio/features/settings/data/repositories/theme_repository_impl.dart';
import 'package:athar_portfolio/features/settings/domain/repositories/theme_repository.dart';
import 'package:athar_portfolio/features/settings/domain/usecases/get_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/usecases/save_theme_mode.dart';
import 'package:athar_portfolio/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

/// Single wiring point for the whole app (CLAUDE.md §B.6).
///
/// Cubits are registered as factories — each screen gets a fresh instance —
/// while use cases, repositories and data sources are stateless singletons.
Future<void> configureDependencies({
  SharedPreferences? preferences,
  AssetBundle? assetBundle,
  bool? isWebPlatform,
}) async {
  final prefs = preferences ?? await SharedPreferences.getInstance();
  final bundle = assetBundle ?? rootBundle;

  // ── External ────────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<SharedPreferences>(() => prefs)
    ..registerLazySingleton<AssetBundle>(() => bundle);

  // ── Data sources ────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<PortfolioLocalDataSource>(
      () => PortfolioLocalDataSourceImpl(bundle: sl()),
    )
    ..registerLazySingleton<LinkLauncherDataSource>(UrlLauncherDataSource.new)
    ..registerLazySingleton<CvAssetDataSource>(
      () => BundleCvAssetDataSource(bundle: sl()),
    )
    ..registerLazySingleton<ThemeLocalDataSource>(
      () => PreferencesThemeLocalDataSource(preferences: sl()),
    );

  // ── Repositories ────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<PortfolioRepository>(
      () => PortfolioRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(
        launcher: sl(),
        cvAssets: sl(),
        isWebPlatform: isWebPlatform ?? kIsWeb,
      ),
    )
    ..registerLazySingleton<ThemeRepository>(
      () => ThemeRepositoryImpl(localDataSource: sl()),
    );

  // ── Use cases ───────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<GetPortfolio>(() => GetPortfolio(sl()))
    ..registerLazySingleton<SendContactMessage>(() => SendContactMessage(sl()))
    ..registerLazySingleton<OpenExternalLink>(() => OpenExternalLink(sl()))
    ..registerLazySingleton<CheckCvAvailability>(() => CheckCvAvailability(sl()))
    ..registerLazySingleton<OpenCv>(() => OpenCv(sl()))
    ..registerLazySingleton<GetThemeMode>(() => GetThemeMode(sl()))
    ..registerLazySingleton<SaveThemeMode>(() => SaveThemeMode(sl()));

  // ── Cubits ──────────────────────────────────────────────────────────────
  sl
    ..registerFactory<PortfolioCubit>(() => PortfolioCubit(getPortfolio: sl()))
    ..registerFactory<ContactFormCubit>(
      () => ContactFormCubit(sendContactMessage: sl()),
    )
    ..registerFactory<ContactLinksCubit>(
      () => ContactLinksCubit(openExternalLink: sl()),
    )
    ..registerFactory<CvCubit>(
      () => CvCubit(checkCvAvailability: sl(), openCv: sl()),
    )
    ..registerFactory<ThemeCubit>(
      () => ThemeCubit(getThemeMode: sl(), saveThemeMode: sl()),
    );
}

/// Test helper: clears every registration.
Future<void> resetDependencies() => sl.reset();
