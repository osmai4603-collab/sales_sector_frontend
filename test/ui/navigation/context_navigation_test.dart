import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart' hide CustomerStatus;
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/application/models/models.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';
import 'package:sales_sector_frontend/repositories/catalog_repository.dart';
import 'package:sales_sector_frontend/repositories/customers_repository.dart';
import 'package:sales_sector_frontend/repositories/pricing_repository.dart';
import 'package:sales_sector_frontend/ui/screens/customers/customers_screen.dart';
import 'package:sales_sector_frontend/ui/screens/customers/widgets/customer_profile_card.dart';
import 'package:sales_sector_frontend/ui/screens/pricing/pricing_draft_context.dart';
import 'package:sales_sector_frontend/ui/screens/pricing/pricing_simulator_screen.dart';

void main() {
  testWidgets('customer profile actions carry customer context', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/customers/customer-1042',
      routes: [
        GoRoute(
          path: '/customers/:id',
          builder: (context, state) => Scaffold(
            body: CustomerProfileCard(
              customer: Customer(
                uuid: 'customer-1042',
                code: 'CUST-1042',
                name: 'Kuwait Customer',
                currency: 'KWD',
                paymentDays: 30,
                status: CustomerStatus.active,
                createdDate: '2026-01-01',
                addresses: const [],
              ),
              isArabic: false,
              onStatusSelected: (_) {},
            ),
          ),
        ),
        GoRoute(
          path: '/quotations',
          builder: (context, state) => Scaffold(
            body: Text(
              'quotations:${state.uri.queryParameters['customer_id']}',
            ),
          ),
        ),
        GoRoute(
          path: '/orders',
          builder: (context, state) => Scaffold(
            body: Text('orders:${state.uri.queryParameters['customer_id']}'),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        theme: const SalesCoreTheme().light,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create quotation'));
    await tester.pumpAndSettle();
    expect(find.text('quotations:customer-1042'), findsOneWidget);

    router.go('/customers/customer-1042');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create sales order'));
    await tester.tap(find.text('Create sales order'));
    await tester.pumpAndSettle();
    expect(find.text('orders:customer-1042'), findsOneWidget);
  });

  testWidgets('pricing actions pass customer and draft context', (
    tester,
  ) async {
    final customersController = CustomersController(
      repository: _FakeCustomersRepository(),
    );
    final catalogController = CatalogController(
      repository: _FakeCatalogRepository(),
    );
    final pricingController = PricingController(
      repository: _FakePricingRepository(),
    );
    GoRouter? router;
    router = GoRouter(
      initialLocation: '/pricing',
      routes: [
        GoRoute(
          path: '/pricing',
          builder: (context, state) => Scaffold(
            body: PricingSimulatorScreen(
              initialCustomerId: state.uri.queryParameters['customer_id'],
              initialDraft: state.extra is PricingDraftContext
                  ? state.extra as PricingDraftContext
                  : null,
              pricingController: pricingController,
              customersController: customersController,
              catalogController: catalogController,
            ),
          ),
        ),
        GoRoute(
          path: '/quotations',
          builder: (context, state) {
            final draft = state.extra;
            return Scaffold(
              body: Text(
                'quotations:${state.uri.queryParameters['customer_id']}:'
                '${draft is PricingDraftContext ? draft.lines.length : -1}:'
                '${draft is PricingDraftContext ? draft.currency : '-'}:'
                '${draft is PricingDraftContext ? draft.result?.total.toPlainString() ?? '-' : '-'}',
              ),
            );
          },
        ),
        GoRoute(
          path: '/orders',
          builder: (context, state) {
            final draft = state.extra;
            return Scaffold(
              body: Text(
                'orders:${state.uri.queryParameters['customer_id']}:'
                '${draft is PricingDraftContext ? draft.lines.length : -1}:'
                '${draft is PricingDraftContext ? draft.currency : '-'}:'
                '${draft is PricingDraftContext ? draft.result?.total.toPlainString() ?? '-' : '-'}',
              ),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        theme: const SalesCoreTheme().light,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<CustomerViewModel>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kuwait Customer').last);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byType(DropdownButtonFormField<SellableItemViewModel>),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Server Product').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add line'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Calculate'));
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create quotation'));
    await tester.tap(find.text('Create quotation'));
    await tester.pumpAndSettle();
    expect(find.text('quotations:customer-1:1:KWD:11.912000'), findsOneWidget);

    router.go(
      '/pricing',
      extra: PricingDraftContext(
        customerId: 'customer-1',
        currency: 'KWD',
        lines: [
          PricingDraftLine(
            productId: 'product-1',
            sku: 'SKU-1',
            name: 'Server Product',
            quantity: DecimalMoney.parse('1', places: 3),
            unitPrice: DecimalMoney.zero(places: 3),
            lineDiscountPct: DecimalMoney.zero(places: 3),
            taxRate: DecimalMoney.zero(places: 3),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue to order'));
    await tester.tap(find.text('Continue to order'));
    await tester.pumpAndSettle();
    expect(find.text('orders:customer-1:1:KWD:-'), findsOneWidget);

    await customersController.close();
    await catalogController.close();
    await pricingController.close();
  });
}

class _FakeCustomersRepository implements CustomersRepository {
  @override
  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<CustomerProfile>(
      page: 1,
      pageSize: 20,
      total: 1,
      items: [
        CustomerProfile(
          id: 'customer-1',
          tenantId: 'tenant',
          companyId: 'company',
          customerCode: 'C-1',
          customerRef: 'C-1',
          name: 'Kuwait Customer',
          defaultCurrency: 'KWD',
          paymentTermsDays: 30,
          status: 'Active',
        ),
      ],
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCatalogRepository implements CatalogRepository {
  @override
  Future<ApiResult<List<SellableItem>>> listProducts({
    RequestContext? context,
  }) async => const ApiSuccess([
    SellableItem(
      id: 'product-1',
      tenantId: 'tenant',
      companyId: 'company',
      sku: 'SKU-1',
      itemRef: 'ITEM-1',
      name: 'Server Product',
      itemType: 'GOODS',
      baseUomId: 'uom-1',
      taxCode: 'TAX-1',
      isSellable: true,
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePricingRepository implements PricingRepository {
  @override
  Future<ApiResult<PricingBreakdown>> quote(
    PricingRequest request, {
    RequestContext? context,
  }) async => const ApiSuccess(
    PricingBreakdown(
      currency: 'KWD',
      subtotal: '12.345',
      lineDiscountTotal: '1.000',
      documentDiscountTotal: '0',
      taxTotal: '0.567',
      total: '11.912',
      lines: [
        LinePricing(
          productId: 'product-1',
          quantity: '1',
          unitPrice: '0',
          lineDiscount: '0',
          tax: '0',
          net: '0',
          total: '0',
        ),
      ],
      requiresDiscountApproval: false,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
