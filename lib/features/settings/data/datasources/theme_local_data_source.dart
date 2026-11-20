import 'package:athar_portfolio/core/error/exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ThemeLocalDataSource {
  /// Returns `null` when the visitor has never chosen a theme.
  Future<String?> readThemeMode();

  Future<void> writeThemeMode(String value);
}

class PreferencesThemeLocalDataSource implements ThemeLocalDataSource {
  const PreferencesThemeLocalDataSource({required SharedPreferences preferences})
      : _preferences = preferences;

  static const String _key = 'athar_portfolio.theme_mode';

  final SharedPreferences _preferences;

  @override
  Future<String?> readThemeMode() async {
    try {
      return _preferences.getString(_key);
    } catch (error) {
      throw CacheException('Could not read the saved theme: $error');
    }
  }

  @override
  Future<void> writeThemeMode(String value) async {
    try {
      await _preferences.setString(_key, value);
    } catch (error) {
      throw CacheException('Could not save the theme: $error');
    }
  }
}
