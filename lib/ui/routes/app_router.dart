import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import '../../application/features/features.dart';
import '../../core/di/injection.dart';
import '../../core/network/session_controller.dart';
import '../layouts/app_shell.dart';
import '../state/app_ui_state_controller.dart';
import '../widgets/dirty_form_guard.dart';
import '../widgets/global_error_controller.dart';
import '../screens/auth/login_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/catalog/product_catalog_screen.dart';
import '../screens/pricing/pricing_simulator_screen.dart';
import '../screens/pricing/pricing_draft_context.dart';
import '../screens/customers/customers_screen.dart';
import '../screens/quotations/quotations_screen.dart';
import '../screens/orders/sales_orders_screen.dart';
import '../screens/deliveries/delivery_recording_screen.dart';
import '../screens/deliveries/delivery_history_screen.dart';
import '../screens/invoicing/invoicing_screen.dart';
import '../screens/payments/payments_screen.dart';
import '../screens/returns/sales_returns_screen.dart';
import 'app_routes.dart';

class _SessionRefreshListenable extends ChangeNotifier {
  _SessionRefreshListenable(Stream<SessionEvent> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<SessionEvent> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  AppRouter({
    required this.uiState,
    required this.sessionController,
    GlobalErrorController? errorController,
  }) : dirtyFormGuard = DirtyFormGuard(),
       errorController = errorController ?? GlobalErrorController();

  final AppUiStateController uiState;
  final SessionController sessionController;
  final DirtyFormGuard dirtyFormGuard;
  final GlobalErrorController errorController;
  late final _SessionRefreshListenable _sessionRefreshListenable =
      _SessionRefreshListenable(sessionController.stream);

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.reports,
    refreshListenable: _sessionRefreshListenable,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final scope = sessionController.scope;
      if (sessionController.isExpired) {
        if (state.uri.path == AppRoutes.login ||
            state.uri.path == '/unauthenticated') {
          return AppRoutes.reports;
        }
        return null;
      }
      if (!scope.isAuthenticated) {
        if (state.uri.path == AppRoutes.login) return null;
        return AppRoutes.login;
      }
      final landingRoute = scope.hasPermission('sales.read')
          ? AppRoutes.reports
          : scope.hasAnyPermission(['sales.create', 'sales.modify'])
          ? AppRoutes.customers
          : scope.hasPermission('sales.payment.record')
          ? AppRoutes.payments
          : scope.hasPermission('sales.approve')
          ? AppRoutes.orders
          : AppRoutes.login;
      if (state.uri.path == AppRoutes.login ||
          state.uri.path == '/unauthenticated') {
        return landingRoute == AppRoutes.login ? null : landingRoute;
      }

      const routePermissions = <String, List<String>>{
        AppRoutes.customers: ['sales.read', 'sales.create', 'sales.modify'],
        AppRoutes.customerDetail: [
          'sales.read',
          'sales.create',
          'sales.modify',
        ],
        AppRoutes.products: ['sales.read', 'sales.modify'],
        AppRoutes.productDetail: ['sales.read', 'sales.modify'],
        AppRoutes.pricingSimulator: ['sales.read', 'pricing.read'],
        AppRoutes.quotations: ['sales.create', 'sales.modify'],
        AppRoutes.orders: ['sales.create', 'sales.approve', 'sales.modify'],
        AppRoutes.deliveries: ['sales.read'],
        AppRoutes.deliveryDetail: ['sales.read'],
        AppRoutes.deliveriesNew: ['sales.modify'],
        AppRoutes.invoices: ['sales.create', 'sales.approve', 'sales.modify'],
        AppRoutes.payments: [
          'sales.read',
          'sales.payment.record',
          'sales.modify',
        ],
        AppRoutes.returns: [
          'sales.read',
          'sales.create',
          'sales.approve',
          'sales.modify',
        ],
        AppRoutes.reports: ['sales.read'],
      };
      var routePath = state.uri.path;
      if (routePath.startsWith('${AppRoutes.customers}/')) {
        routePath = AppRoutes.customerDetail;
      } else if (routePath.startsWith('${AppRoutes.products}/')) {
        routePath = AppRoutes.productDetail;
      } else if (routePath.startsWith('${AppRoutes.deliveries}/') &&
          routePath != AppRoutes.deliveriesNew) {
        routePath = AppRoutes.deliveryDetail;
      }
      final required = routePermissions[routePath];
      if (required != null && !scope.hasAnyPermission(required)) {
        return landingRoute;
      }
      if (state.uri.path == '/') return landingRoute;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/unauthenticated',
        redirect: (context, state) => AppRoutes.login,
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(
            uiState: uiState,
            sessionController: sessionController,
            errorController: errorController,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.reports,
            name: AppRouteNames.reports,
            builder: (context, state) {
              final params = state.uri.queryParameters;
              final tab = switch (params['tab']) {
                'backlog' => ReportsTab.backlog,
                'aging' => ReportsTab.aging,
                _ => ReportsTab.summary,
              };
              final page = int.tryParse(params['page'] ?? '');
              final pageSize = int.tryParse(params['page_size'] ?? '');
              return ReportsScreen(
                initialTab: tab,
                initialFrom: params['from'],
                initialTo: params['to'],
                initialPage: page != null && page > 0 ? page : 1,
                initialPageSize:
                    pageSize != null && pageSize > 0 && pageSize <= 200
                    ? pageSize
                    : 50,
              );
            },
          ),
          GoRoute(
            path: AppRoutes.customers,
            name: AppRouteNames.customers,
            builder: (context, state) => CustomersScreen(
              canCreate: sessionController.scope.hasPermission('sales.create'),
              canChangeStatus: sessionController.scope.hasPermission(
                'sales.modify',
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.customerDetail,
            name: AppRouteNames.customerDetail,
            builder: (context, state) => CustomersScreen(
              initialCustomerId: state.pathParameters['id'],
              canCreate: sessionController.scope.hasPermission('sales.create'),
              canChangeStatus: sessionController.scope.hasPermission(
                'sales.modify',
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.products,
            name: AppRouteNames.products,
            builder: (context, state) => ProductCatalogScreen(
              canCreate:
                  sessionController.scope.roles.contains('sales.modify') ||
                  sessionController.scope.permissions.contains('sales.modify'),
            ),
          ),
          GoRoute(
            path: AppRoutes.productDetail,
            name: AppRouteNames.productDetail,
            builder: (context, state) => ProductCatalogScreen(
              initialProductId: state.pathParameters['id'],
              canCreate:
                  sessionController.scope.roles.contains('sales.modify') ||
                  sessionController.scope.permissions.contains('sales.modify'),
            ),
          ),
          GoRoute(
            path: AppRoutes.pricingSimulator,
            name: AppRouteNames.pricingSimulator,
            builder: (context, state) => PricingSimulatorScreen(
              initialCustomerId: state.uri.queryParameters['customer_id'],
              initialDraft: state.extra is PricingDraftContext
                  ? state.extra as PricingDraftContext
                  : null,
            ),
          ),
          GoRoute(
            path: AppRoutes.quotations,
            name: AppRouteNames.quotations,
            onExit: (context, state) => dirtyFormGuard.confirmExit(context),
            builder: (context, state) => QuotationsScreen(
              dirtyFormGuard: dirtyFormGuard,
              canCreateQuotation: sessionController.scope.hasPermission(
                'sales.create',
              ),
              canConfirmQuotation: sessionController.scope.hasPermission(
                'sales.modify',
              ),
              initialCustomerId: state.uri.queryParameters['customer_id'],
              initialDraft: state.extra is PricingDraftContext
                  ? state.extra as PricingDraftContext
                  : null,
            ),
          ),
          GoRoute(
            path: AppRoutes.orders,
            name: AppRouteNames.orders,
            builder: (context, state) => SalesOrdersScreen(
              initialOrderId: state.uri.queryParameters['order_id'],
              initialCustomerId: state.uri.queryParameters['customer_id'],
              initialDraft: state.extra is PricingDraftContext
                  ? state.extra as PricingDraftContext
                  : null,
              currentUserId: sessionController.scope.userId,
            ),
          ),
          GoRoute(
            path: AppRoutes.deliveries,
            name: AppRouteNames.deliveries,
            builder: (context, state) => DeliveryHistoryScreen(
              initialOrderId: state.uri.queryParameters['order_id'],
              initialQuery: state.uri.queryParameters['q'],
            ),
          ),
          GoRoute(
            path: AppRoutes.deliveriesNew,
            name: AppRouteNames.deliveriesNew,
            onExit: (context, state) => dirtyFormGuard.confirmExit(context),
            builder: (context, state) => DeliveryRecordingScreen(
              initialOrderId: state.uri.queryParameters['order_id'],
            ),
          ),
          GoRoute(
            path: AppRoutes.deliveryDetail,
            name: AppRouteNames.deliveryDetail,
            builder: (context, state) => DeliveryDetailScreen(
              deliveryId: state.pathParameters['id']!,
              initialOrderId: state.uri.queryParameters['order_id'],
              initialQuery: state.uri.queryParameters['q'],
            ),
          ),
          GoRoute(
            path: AppRoutes.invoices,
            name: AppRouteNames.invoices,
            builder: (context, state) => InvoicingScreen(
              currentUserId: sessionController.scope.userId,
              invoicingController: sl<InvoicingController>(),
            ),
          ),
          GoRoute(
            path: AppRoutes.payments,
            name: AppRouteNames.payments,
            onExit: (context, state) => dirtyFormGuard.confirmExit(context),
            builder: (context, state) => PaymentsScreen(
              dirtyFormGuard: dirtyFormGuard,
              canRecordPayments: sessionController.scope.hasPermission(
                'sales.payment.record',
              ),
              canRefundPayments: sessionController.scope.hasPermission(
                'sales.modify',
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.returns,
            name: AppRouteNames.returns,
            onExit: (context, state) => dirtyFormGuard.confirmExit(context),
            builder: (context, state) => SalesReturnsScreen(
              canCreateReturns: sessionController.scope.hasPermission(
                'sales.create',
              ),
              canApproveReturns: sessionController.scope.hasPermission(
                'sales.approve',
              ),
              canModifyReturns: sessionController.scope.hasPermission(
                'sales.modify',
              ),
            ),
          ),
        ],
      ),
    ],
  );

  void dispose() {
    router.dispose();
    _sessionRefreshListenable.dispose();
  }
}
