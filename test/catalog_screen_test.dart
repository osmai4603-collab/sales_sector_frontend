import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';
import 'package:sales_sector_frontend/ui/screens/catalog/product_catalog_screen.dart';

class _FakeCatalogRepository implements CatalogRepository {
  _FakeCatalogRepository({this.items = const [], this.uoms = const []});

  final List<SellableItem> items;
  final List<UnitOfMeasure> uoms;

  @override
  Future<ApiResult<List<SellableItem>>> listProducts({
    RequestContext? context,
  }) async => ApiSuccess(items);

  @override
  Future<ApiResult<List<UnitOfMeasure>>> listUoms({
    RequestContext? context,
  }) async => ApiSuccess(uoms);

  @override
  Future<ApiResult<SellableItem>> getProduct(
    String id, {
    RequestContext? context,
  }) async {
    SellableItem? item;
    for (final value in items) {
      if (value.id == id) {
        item = value;
        break;
      }
    }
    return item == null
        ? ApiFailure(ResourceError('Product not found'))
        : ApiSuccess(item);
  }

  @override
  Future<ApiResult<SellableItem>> createProduct(
    CreateProductRequest request, {
    RequestContext? context,
  }) async => ApiSuccess(
    SellableItem(
      id: 'ITEM-NEW',
      tenantId: '',
      companyId: '',
      sku: request.sku,
      itemRef: request.itemRef,
      name: request.name,
      itemType: request.itemType,
      baseUomId: request.baseUomId,
      taxCode: request.taxCode,
      isSellable: request.isSellable,
    ),
  );
}

void main() {
  testWidgets('catalog loads server products and filters them', (tester) async {
    final controller = CatalogController(
      repository: _FakeCatalogRepository(
        items: const [
          SellableItem(
            id: 'ITEM-1',
            tenantId: '',
            companyId: '',
            sku: 'SKU-CEMENT',
            itemRef: 'ITEM-001',
            name: 'Portland Cement',
            itemType: 'GOODS',
            baseUomId: 'UOM-BAG',
            taxCode: 'TAX-15',
            isSellable: true,
          ),
          SellableItem(
            id: 'ITEM-2',
            tenantId: '',
            companyId: '',
            sku: 'SKU-SERVICE',
            itemRef: 'ITEM-002',
            name: 'Water Supply',
            itemType: 'SERVICE',
            baseUomId: 'UOM-HOUR',
            isSellable: true,
          ),
        ],
        uoms: const [
          UnitOfMeasure(id: 'UOM-BAG', code: 'BAG', name: 'Bag'),
          UnitOfMeasure(id: 'UOM-HOUR', code: 'HOUR', name: 'Hour'),
        ],
      ),
    );

    final router = GoRouter(
      initialLocation: '/products',
      routes: [
        GoRoute(
          path: '/products',
          builder: (context, state) => Scaffold(
            body: ProductCatalogScreen(controller: controller, canCreate: true),
          ),
        ),
        GoRoute(
          path: '/products/:id',
          builder: (context, state) => Scaffold(
            body: ProductCatalogScreen(
              controller: controller,
              initialProductId: state.pathParameters['id'],
              canCreate: true,
            ),
          ),
        ),
        GoRoute(
          path: '/pricing-simulator',
          builder: (context, state) => const Text('Pricing destination'),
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

    expect(find.text('Portland Cement'), findsOneWidget);
    expect(find.text('Water Supply'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'cement');
    await tester.pumpAndSettle();
    expect(find.text('Portland Cement'), findsOneWidget);
    expect(find.text('Water Supply'), findsNothing);

    await tester.tap(find.text('Create product'));
    await tester.pumpAndSettle();
    expect(find.text('Base UOM'), findsOneWidget);

    await controller.close();
    router.dispose();
  });

  testWidgets('catalog renders empty state', (tester) async {
    final controller = CatalogController(repository: _FakeCatalogRepository());

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        theme: const SalesCoreTheme().light,
        home: Scaffold(body: ProductCatalogScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No products'), findsOneWidget);
    await controller.close();
  });
}
