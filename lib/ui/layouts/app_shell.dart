import 'package:flutter/material.dart';
import 'package:sales_api/sales_api.dart';

import '../../core/auth/auth_service.dart';
import '../../core/di/injection.dart';
import '../../core/network/session_controller.dart';
import '../../core/network/token_storage_provider.dart';
import '../../core/themes/design_tokens.dart';
import '../state/app_ui_state_controller.dart';
import '../widgets/global_error_banner.dart';
import '../widgets/global_error_controller.dart';
import 'app_sidebar.dart';
import 'app_top_utility_bar.dart';
import 'session_scope_guard.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.uiState,
    required this.sessionController,
    this.errorBanner,
    this.errorController,
  });

  final Widget child;
  final AppUiStateController uiState;
  final SessionController sessionController;
  final GlobalErrorAlertBanner? errorBanner;
  final GlobalErrorController? errorController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _sidebarCollapsed = false;
  SessionScope get _scope => widget.sessionController.scope;
  Set<String> get _navigationGrants => {..._scope.roles, ..._scope.permissions};

  @override
  void initState() {
    super.initState();
    widget.uiState.addListener(_onUiStateChanged);
    widget.errorController?.addListener(_onUiStateChanged);
    _restoreStoredScope();
  }

  Future<void> _restoreStoredScope() async {
    if (sl.isRegistered<TokenProvider>()) {
      final provider = sl<TokenProvider>();
      if (provider is TokenStorageProvider) {
        await provider.getStoredSessionScope();
        if (mounted) setState(() {});
      }
    }
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.uiState, widget.uiState)) {
      oldWidget.uiState.removeListener(_onUiStateChanged);
      widget.uiState.addListener(_onUiStateChanged);
    }
    if (!identical(oldWidget.errorController, widget.errorController)) {
      oldWidget.errorController?.removeListener(_onUiStateChanged);
      widget.errorController?.addListener(_onUiStateChanged);
    }
  }

  @override
  void dispose() {
    widget.uiState.removeListener(_onUiStateChanged);
    widget.errorController?.removeListener(_onUiStateChanged);
    super.dispose();
  }

  void _onUiStateChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return SessionScopeGuard(
      controller: widget.sessionController,
      onReauthenticate: () {
        if (!sl.isRegistered<AuthService>() ||
            widget.sessionController.isAuthenticated) {
          return Future.value(false);
        }
        return sl<AuthService>().refreshToken();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isDrawer = width < SalesLayout.narrowBreakpoint;
          final isRail =
              width >= SalesLayout.narrowBreakpoint &&
              width < SalesLayout.desktopBreakpoint;

          final sidebar = AppSidebar(
            locale: widget.uiState.locale,
            roles: _navigationGrants,
            isRail: isRail || _sidebarCollapsed,
          );

          final topBar = AppTopUtilityBar(
            uiState: widget.uiState,
            onMenuPressed: () {
              if (isDrawer) {
                _scaffoldKey.currentState?.openDrawer();
              } else {
                setState(() => _sidebarCollapsed = !_sidebarCollapsed);
              }
            },
            tenantId: _scope.tenantId,
            companyId: _scope.companyId,
          );

          final controlledError = widget.errorController?.error;
          final visibleErrorBanner =
              widget.errorBanner ??
              (controlledError == null
                  ? null
                  : GlobalErrorAlertBanner(
                      status: controlledError.status,
                      message: controlledError.message,
                      code: controlledError.code,
                      correlationId: controlledError.correlationId,
                    ));

          final canvas = Column(
            children: [
              topBar,
              ?visibleErrorBanner,
              Expanded(
                child: ColoredBox(
                  color: SalesThemeTokens.of(context).colors.bgCanvas,
                  child: widget.child,
                ),
              ),
            ],
          );

          return Scaffold(
            key: _scaffoldKey,
            drawerEnableOpenDragGesture: isDrawer,
            drawer: isDrawer
                ? SizedBox(
                    width: SalesLayout.sidebarExpandedWidth,
                    child: AppSidebar(
                      locale: widget.uiState.locale,
                      roles: _navigationGrants,
                    ),
                  )
                : null,
            body: Row(
              textDirection: Directionality.of(context),
              children: [
                if (!isDrawer) sidebar,
                Expanded(
                  child: Semantics(
                    label: widget.uiState.locale.languageCode == 'ar'
                        ? 'المحتوى الرئيسي'
                        : 'Main content',
                    child: canvas,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
