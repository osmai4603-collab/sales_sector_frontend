import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/application/models/models.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';
import 'package:sales_sector_frontend/ui/screens/pricing/pricing_simulator_screen.dart';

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
  PricingRequest? request;

  @override
  Future<ApiResult<PricingBreakdown>> quote(
    PricingRequest request, {
    RequestContext? context,
  }) async {
    this.request = request;
    return const ApiSuccess(
      PricingBreakdown(
        currency: 'KWD',
        subtotal: '12.345',
        lineDiscountTotal: '1.000',
        documentDiscountTotal: '0',
        taxTotal: '0.567',
        total: '11.912',
        lines: [],
        requiresDiscountApproval: true,
      ),
    );
  }
}

void main() {
  testWidgets('pricing loads customers and catalog and uses server quote', (
    tester,
  ) async {
    final pricingRepository = _FakePricingRepository();
    final pricingController = PricingController(repository: pricingRepository);
    final customersController = CustomersController(
      repository: _FakeCustomersRepository(),
    );
    final catalogController = CatalogController(
      repository: _FakeCatalogRepository(),
    );

    final router = GoRouter(
      initialLocation: '/pricing',
      routes: [
        GoRoute(
          path: '/pricing',
          builder: (context, state) => Scaffold(
            body: PricingSimulatorScreen(
              pricingController: pricingController,
              customersController: customersController,
              catalogController: catalogController,
            ),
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
    expect(find.text('SKU-1'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '12.345');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    expect(pricingRepository.request, isNotNull);
    expect(pricingRepository.request!.currency, 'KWD');
    expect(pricingRepository.request!.lines.single.productId, 'product-1');
    expect(find.textContaining('11.912'), findsOneWidget);
    expect(find.textContaining('RequiresDiscountApproval'), findsOneWidget);

    await customersController.close();
    await catalogController.close();
    await pricingController.close();
  });
}
