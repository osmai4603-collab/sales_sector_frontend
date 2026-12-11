import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/di/injection.dart';
import '../core/themes/sales_theme.dart';
import '../ui/routes/app_router.dart';
import '../ui/state/app_ui_state_controller.dart';
import '../ui/widgets/global_error_controller.dart';

class SalesApp extends StatefulWidget {
  const SalesApp({super.key, this.initialThemeMode});

  /// Optional override used by tests and by `main()` after reading the stored
  /// preference, so the persisted theme is applied before the first paint.
  final ThemeMode? initialThemeMode;

  @override
  State<SalesApp> createState() => _SalesAppState();
}

class _SalesAppState extends State<SalesApp> {
  late final SalesTheme _theme;
  late final AppUiStateController _uiState;
  late final AppRouter _appRouter;
  late final GlobalErrorController _errorController;

  @override
  void initState() {
    super.initState();
    _theme = sl<SalesTheme>();
    final preferences = sl<SharedPreferences>();
    _uiState = AppUiStateController(
      preferences: preferences,
      initialThemeMode: widget.initialThemeMode,
    );
    _uiState.addListener(_onUiStateChanged);
    _errorController = GlobalErrorController();
    _appRouter = AppRouter(
      uiState: _uiState,
      sessionController: sl(),
      errorController: _errorController,
    );
  }

  void _onUiStateChanged() => setState(() {});

  @override
  void dispose() {
    _uiState.removeListener(_onUiStateChanged);
    _appRouter.router.dispose();
    _errorController.dispose();
    _uiState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sales Sector',
      debugShowCheckedModeBanner: false,
      locale: _uiState.locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _theme.light,
      darkTheme: _theme.dark,
      themeMode: _uiState.themeMode,
      routerConfig: _appRouter.router,
    );
  }
}
