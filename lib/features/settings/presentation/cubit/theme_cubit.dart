import 'package:athar_portfolio/core/utils/api_result.dart';
import 'package:athar_portfolio/features/settings/domain/entities/app_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/usecases/get_theme_mode.dart';
import 'package:athar_portfolio/features/settings/domain/usecases/save_theme_mode.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Theme preference, persisted through use cases so no layer is skipped.
class ThemeCubit extends Cubit<AppThemeMode> {
  ThemeCubit({
    required GetThemeMode getThemeMode,
    required SaveThemeMode saveThemeMode,
  })  : _getThemeMode = getThemeMode,
        _saveThemeMode = saveThemeMode,
        super(AppThemeMode.dark);

  final GetThemeMode _getThemeMode;
  final SaveThemeMode _saveThemeMode;

  Future<void> load() async {
    final result = await _getThemeMode();
    if (result case Success<AppThemeMode>(:final data)) {
      emit(data);
    }
    // A read failure keeps the aurora dark default — nothing to tell the user.
  }

  Future<void> toggle() =>
      select(state == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark);

  Future<void> select(AppThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    // Persistence is best-effort: the UI already reflects the choice.
    await _saveThemeMode(mode);
  }
}
