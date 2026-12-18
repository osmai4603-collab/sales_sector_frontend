import 'package:flutter/material.dart';

import '../../core/network/session_controller.dart';
import '../routes/app_routes.dart';

@immutable
class NavigationGroup {
  const NavigationGroup({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    required this.permissions,
    required this.destinations,
  });

  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final List<String> permissions;
  final List<NavigationDestination> destinations;

  String labelFor(Locale locale) =>
      locale.languageCode == 'ar' ? labelAr : labelEn;
}

@immutable
class NavigationDestination {
  const NavigationDestination({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.route,
    required this.icon,
    required this.permissions,
  });

  final String id;
  final String labelAr;
  final String labelEn;
  final String route;
  final IconData icon;
  final List<String> permissions;

  String labelFor(Locale locale) =>
      locale.languageCode == 'ar' ? labelAr : labelEn;
}

abstract final class NavigationItems {
  static const groups = <NavigationGroup>[
    NavigationGroup(
      id: 'UX-IA-001',
      labelAr: 'العمليات والتقارير',
      labelEn: 'Operations & Reports',
      icon: Icons.analytics_outlined,
      permissions: ['sales.read'],
      destinations: [
        NavigationDestination(
          id: 'UX-IA-002',
          labelAr: 'لوحة العمليات والتقارير',
          labelEn: 'Sales Operations & Aging Reports',
          route: AppRoutes.reports,
          icon: Icons.assessment_outlined,
          permissions: ['sales.read'],
        ),
      ],
    ),
    NavigationGroup(
      id: 'UX-IA-003',
      labelAr: 'البيانات الأساسية والتسعير',
      labelEn: 'Master Data & Pricing',
      icon: Icons.inventory_2_outlined,
      permissions: ['sales.read', 'pricing.read'],
      destinations: [
        NavigationDestination(
          id: 'UX-IA-004',
          labelAr: 'العملاء',
          labelEn: 'Customers',
          route: AppRoutes.customers,
          icon: Icons.people_outline,
          permissions: ['sales.read', 'sales.create', 'sales.modify'],
        ),
        NavigationDestination(
          id: 'UX-IA-005',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          route: AppRoutes.products,
          icon: Icons.category_outlined,
          permissions: ['sales.read', 'sales.modify'],
        ),
        NavigationDestination(
          id: 'UX-IA-006',
          labelAr: 'حاسبة التسعير',
          labelEn: 'Pricing Simulator',
          route: AppRoutes.pricingSimulator,
          icon: Icons.calculate_outlined,
          permissions: ['sales.read', 'pricing.read'],
        ),
      ],
    ),
    NavigationGroup(
      id: 'UX-IA-007',
      labelAr: 'تنفيذ المبيعات',
      labelEn: 'Sales Execution',
      icon: Icons.point_of_sale_outlined,
      permissions: [
        'sales.read',
        'sales.create',
        'sales.modify',
        'sales.approve',
      ],
      destinations: [
        NavigationDestination(
          id: 'UX-IA-008',
          labelAr: 'عروض الأسعار',
          labelEn: 'Quotations',
          route: AppRoutes.quotations,
          icon: Icons.request_quote_outlined,
          permissions: ['sales.create', 'sales.modify'],
        ),
        NavigationDestination(
          id: 'UX-IA-009',
          labelAr: 'أوامر البيع والاعتمادات',
          labelEn: 'Sales Orders & Approvals',
          route: AppRoutes.orders,
          icon: Icons.receipt_long_outlined,
          permissions: ['sales.create', 'sales.approve', 'sales.modify'],
        ),
        NavigationDestination(
          id: 'UX-IA-010-HISTORY',
          labelAr: 'سجل التسليمات',
          labelEn: 'Delivery History',
          route: AppRoutes.deliveries,
          icon: Icons.local_shipping_outlined,
          permissions: ['sales.read'],
        ),
        NavigationDestination(
          id: 'UX-IA-010',
          labelAr: 'تسجيل التسليم',
          labelEn: 'Delivery Recording',
          route: AppRoutes.deliveriesNew,
          icon: Icons.local_shipping_outlined,
          permissions: ['sales.modify'],
        ),
      ],
    ),
    NavigationGroup(
      id: 'UX-IA-011',
      labelAr: 'الفوترة والتحصيل والمرتجعات',
      labelEn: 'Billing, Collections & Returns',
      icon: Icons.account_balance_wallet_outlined,
      permissions: [
        'sales.read',
        'sales.create',
        'sales.modify',
        'sales.approve',
        'sales.payment.record',
      ],
      destinations: [
        NavigationDestination(
          id: 'UX-IA-012',
          labelAr: 'الفواتير وإشعارات التسوية',
          labelEn: 'Invoicing & Adjustment Notes',
          route: AppRoutes.invoices,
          icon: Icons.description_outlined,
          permissions: ['sales.create', 'sales.approve', 'sales.modify'],
        ),
        NavigationDestination(
          id: 'UX-IA-013',
          labelAr: 'المدفوعات والاسترداد',
          labelEn: 'Payments & Refunds',
          route: AppRoutes.payments,
          icon: Icons.payments_outlined,
          permissions: ['sales.read', 'sales.payment.record', 'sales.modify'],
        ),
        NavigationDestination(
          id: 'UX-IA-014',
          labelAr: 'مرتجعات المبيعات',
          labelEn: 'Sales Returns',
          route: AppRoutes.returns,
          icon: Icons.assignment_return_outlined,
          permissions: ['sales.create', 'sales.approve', 'sales.modify'],
        ),
      ],
    ),
  ];

  static bool isVisible(List<String> itemPermissions, Set<String> roles) {
    if (roles.contains('System Administrator') ||
        roles.contains('system.admin') ||
        roles.contains('*')) {
      return true;
    }
    final rolePermissions = SessionScope.permissionsForRoles(roles);
    return itemPermissions.any(
      (permission) =>
          roles.contains(permission) || rolePermissions.contains(permission),
    );
  }
}
