import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUiStateController extends ChangeNotifier {
  AppUiStateController({
    required SharedPreferences preferences,
    Locale initialLocale = const Locale('ar'),
    ThemeMode? initialThemeMode,
  }) : _preferences = preferences,
       _locale = initialLocale,
       _themeMode = initialThemeMode ?? _readThemeMode(preferences);

  static const _themeModeKey = 'sales.theme_mode';
  final SharedPreferences _preferences;
  Locale _locale;
  ThemeMode _themeMode;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  static ThemeMode _readThemeMode(SharedPreferences preferences) {
    return switch (preferences.getString(_themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void toggleLocale() {
    _locale = _locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    notifyListeners();
  }

  void setLocale(Locale locale) {
    if (locale.languageCode == _locale.languageCode) return;
    _locale = locale;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _preferences.setString(_themeModeKey, mode.name);
    notifyListeners();
  }

  void toggleTheme() {
    setThemeMode(
      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}
