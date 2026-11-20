/// Theme preference, kept Flutter-free so the domain never imports
/// `ThemeMode`. The presentation layer maps it to Material's enum.
enum AppThemeMode {
  system,
  light,
  dark;

  String get storageKey => name;

  static AppThemeMode fromStorage(String? value) => switch (value) {
        'light' => AppThemeMode.light,
        'dark' => AppThemeMode.dark,
        'system' => AppThemeMode.system,
        _ => AppThemeMode.dark,
      };
}
