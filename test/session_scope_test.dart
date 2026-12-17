import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:sales_sector_frontend/app/sales_app.dart';
import 'package:sales_sector_frontend/core/di/injection.dart';
import 'package:sales_sector_frontend/core/network/session_controller.dart';
import 'package:sales_sector_frontend/core/themes/sales_theme.dart';
import 'package:sales_sector_frontend/ui/routes/app_router.dart';
import 'package:sales_sector_frontend/ui/routes/app_routes.dart';
import 'package:sales_sector_frontend/ui/state/app_ui_state_controller.dart';
import 'package:sales_sector_frontend/ui/layouts/session_scope_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  tearDownAll(() async {
    await sl.reset();
  });

  testWidgets('expired session overlays AppShell and restores it', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pumpWidget(const SalesApp());
    await tester.pump(const Duration(milliseconds: 1000));

    sl<SessionController>().emit(SessionEvent.expired);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('انتهت الجلسة'), findsOneWidget);

    sl<SessionController>().emit(SessionEvent.restored);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('انتهت الجلسة'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  test('SessionScope has no fixed identity values', () {
    const scope = SessionScope();

    expect(scope.tenantId, isEmpty);
    expect(scope.companyId, isEmpty);
    expect(scope.userId, isEmpty);
    expect(scope.roles, isEmpty);
    expect(scope.permissions, isEmpty);
    expect(scope.isAuthenticated, isFalse);
  });

  test('backend role names grant matching route permissions', () {
    const manager = SessionScope(roles: {'Sales Manager'}, authenticated: true);
    const administrator = SessionScope(
      roles: {'System Administrator'},
      authenticated: true,
    );

    expect(manager.hasAnyPermission(['sales.read']), isTrue);
    expect(manager.hasAnyPermission(['sales.modify']), isTrue);
    expect(administrator.hasAnyPermission(['sales.read']), isTrue);
    expect(administrator.hasAnyPermission(['sales.modify']), isTrue);
  });

  testWidgets('reauthentication failure does not restore the session', (
    tester,
  ) async {
    final controller = SessionController();
    controller.emit(SessionEvent.expired);

    await tester.pumpWidget(
      MaterialApp(
        theme: sl<SalesTheme>().light,
        home: SessionScopeGuard(
          controller: controller,
          onReauthenticate: () async => false,
          child: const SizedBox(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.tap(find.text('Re-authenticate'));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.text('Session expired'), findsOneWidget);
    expect(controller.isExpired, isTrue);
    controller.dispose();
  });

  testWidgets('unauthenticated router access opens the login screen', (
    tester,
  ) async {
    final preferences = sl<SharedPreferences>();
    final uiState = AppUiStateController(preferences: preferences);
    final controller = SessionController();
    final appRouter = AppRouter(
      uiState: uiState,
      sessionController: controller,
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: sl<SalesTheme>().light,
        routerConfig: appRouter.router,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.text('Sign in'), findsWidgets);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(appRouter.router.routeInformationProvider.value.uri.path, '/login');

    appRouter.dispose();
    uiState.dispose();
    controller.dispose();
  });

  testWidgets('router redirects missing permission to reports', (tester) async {
    final preferences = sl<SharedPreferences>();
    final uiState = AppUiStateController(preferences: preferences);
    final controller = SessionController();
    controller.updateScope(
      const SessionScope(
        userId: 'real-user',
        roles: {'sales.read'},
        authenticated: true,
      ),
    );
    final appRouter = AppRouter(
      uiState: uiState,
      sessionController: controller,
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: sl<SalesTheme>().light,
        routerConfig: appRouter.router,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    appRouter.router.go('/payments');
    await tester.pump(const Duration(milliseconds: 1000));

    expect(
      appRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.reports,
    );

    appRouter.dispose();
    uiState.dispose();
    controller.dispose();
  });
}
