import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/session_controller.dart';
import '../layouts/app_shell.dart';
import '../state/app_ui_state_controller.dart';
import '../widgets/dirty_form_guard.dart';
import '../widgets/global_error_controller.dart';
import 'app_routes.dart';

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

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.reports,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      if (state.uri.path == '/') return AppRoutes.reports;
      return null;
    },
    routes: [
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
            builder: (context, state) => _PlaceholderScreen(
              route: AppRoutes.reports,
              titleAr: 'التقارير والعمليات',
              titleEn: 'Sales Operations & Aging Reports',
              uiState: uiState,
              details: _reportsQueryDetails(state),
            ),
          ),
          GoRoute(
            path: AppRoutes.customers,
            name: AppRouteNames.customers,
            builder: (context, state) => _PlaceholderScreen(
              route: AppRoutes.customers,
              titleAr: 'العملاء',
              titleEn: 'Customers',
              uiState: uiState,
            ),
          ),
          GoRoute(
            path: AppRoutes.customerDetail,
            name: AppRouteNames.customerDetail,
            builder: (context, state) => _PlaceholderScreen(
              route: AppRoutes.customerDetail,
              titleAr: 'تفاصيل العميل',
              titleEn: 'Customer Details',
              uiState: uiState,
              details: {'id': state.pathParameters['id'] ?? ''},
            ),
          ),
          GoRoute(
            path: AppRoutes.products,
            name: AppRouteNames.products,
            builder: (context, state) => _PlaceholderScreen(
              route: AppRoutes.products,
              titleAr: 'كتالوج المنتجات',
              titleEn: 'Product Catalog',
              uiState: uiState,
            ),
          ),
          GoRoute(
            path: AppRoutes.productDetail,
            name: AppRouteNames.productDetail,
            builder: (context, state) => _PlaceholderScreen(
              route: AppRoutes.productDetail,
              titleAr: 'تفاصيل المنتج',
              titleEn: 'Product Details',
              uiState: uiState,
              details: {'id': state.pathParameters['id'] ?? ''},
            ),
          ),
          GoRoute(
            path: AppRoutes.pricingSimulator,
            name: AppRouteNames.pricingSimulator,
            builder: (context, state) => _PlaceholderScreen(
              route: AppRoutes.pricingSimulator,
              titleAr: 'حاسبة التسعير',
              titleEn: 'Pricing Simulator',
              uiState: uiState,
            ),
          ),
          _guardedRoute(
            path: AppRoutes.quotations,
            name: AppRouteNames.quotations,
            titleAr: 'عروض الأسعار',
            titleEn: 'Quotations',
          ),
          _guardedRoute(
            path: AppRoutes.orders,
            name: AppRouteNames.orders,
            titleAr: 'أوامر البيع والاعتمادات',
            titleEn: 'Sales Orders & Approvals',
          ),
          GoRoute(
            path: AppRoutes.deliveriesNew,
            name: AppRouteNames.deliveriesNew,
            onExit: (context, state) => dirtyFormGuard.confirmExit(context),
            builder: (context, state) => _PlaceholderScreen(
              route: AppRoutes.deliveriesNew,
              titleAr: 'تسجيل التسليم',
              titleEn: 'Delivery Recording',
              uiState: uiState,
              details: _deliveryQueryDetails(state),
            ),
          ),
          _guardedRoute(
            path: AppRoutes.invoices,
            name: AppRouteNames.invoices,
            titleAr: 'الفواتير وإشعارات التسوية',
            titleEn: 'Invoicing & Adjustment Notes',
          ),
          _guardedRoute(
            path: AppRoutes.payments,
            name: AppRouteNames.payments,
            titleAr: 'المدفوعات والاسترداد',
            titleEn: 'Payments & Refunds',
          ),
          _guardedRoute(
            path: AppRoutes.returns,
            name: AppRouteNames.returns,
            titleAr: 'مرتجعات المبيعات',
            titleEn: 'Sales Returns',
          ),
        ],
      ),
    ],
  );

  GoRoute _guardedRoute({
    required String path,
    required String name,
    required String titleAr,
    required String titleEn,
  }) {
    return GoRoute(
      path: path,
      name: name,
      onExit: (context, state) => dirtyFormGuard.confirmExit(context),
      builder: (context, state) => _PlaceholderScreen(
        route: path,
        titleAr: titleAr,
        titleEn: titleEn,
        uiState: uiState,
      ),
    );
  }

  Map<String, String> _reportsQueryDetails(GoRouterState state) {
    return {
      for (final key in const ['tab', 'from', 'to', 'page', 'page_size'])
        if (state.uri.queryParameters[key] != null)
          key: state.uri.queryParameters[key]!,
    };
  }

  Map<String, String> _deliveryQueryDetails(GoRouterState state) {
    final orderId = state.uri.queryParameters['order_id'];
    return orderId == null ? const {} : {'order_id': orderId};
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.route,
    required this.titleAr,
    required this.titleEn,
    required this.uiState,
    this.details = const {},
  });

  final String route;
  final String titleAr;
  final String titleEn;
  final AppUiStateController uiState;
  final Map<String, String> details;

  @override
  Widget build(BuildContext context) {
    final isArabic = uiState.locale.languageCode == 'ar';
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? titleAr : titleEn,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isArabic
                        ? 'هذه الشاشة مؤقتة وستكتمل في المراحل التالية.'
                        : 'This screen is a placeholder until the next implementation phases.',
                  ),
                  const SizedBox(height: 8),
                  SelectableText(route),
                  for (final entry in details.entries) ...[
                    const SizedBox(height: 8),
                    Text('${entry.key}: ${entry.value}'),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
