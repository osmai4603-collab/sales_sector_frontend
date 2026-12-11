import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/di/injection.dart';
import '../core/themes/sales_theme.dart';
import 'sales_home_screen.dart';

class SalesApp extends StatefulWidget {
  const SalesApp({super.key, this.initialThemeMode});

  /// Optional override used by tests and by `main()` after reading the stored
  /// preference, so the persisted theme is applied before the first paint.
  final ThemeMode? initialThemeMode;

  @override
  State<SalesApp> createState() => _SalesAppState();
}

class _SalesAppState extends State<SalesApp> {
  static const _themeModeKey = 'sales.theme_mode';

  late final SalesTheme _theme;
  Locale _locale = const Locale('ar');
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _theme = sl<SalesTheme>();
    _themeMode = widget.initialThemeMode ?? _readThemeMode();
  }

  ThemeMode _readThemeMode() {
    if (!sl.isRegistered<SharedPreferences>()) return ThemeMode.system;
    return switch (sl<SharedPreferences>().getString(_themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void _persistThemeMode(ThemeMode mode) {
    if (!sl.isRegistered<SharedPreferences>()) return;
    sl<SharedPreferences>().setString(_themeModeKey, mode.name);
  }

  void _toggleLocale() {
    setState(() {
      _locale = _locale.languageCode == 'ar'
          ? const Locale('en')
          : const Locale('ar');
    });
  }

  void _toggleTheme(bool isDark) {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _themeMode = next);
    _persistThemeMode(next);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sales Sector',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _theme.light,
      darkTheme: _theme.dark,
      themeMode: _themeMode,
      home: SalesHomeScreen(
        theme: _theme,
        locale: _locale,
        onToggleLocale: _toggleLocale,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
