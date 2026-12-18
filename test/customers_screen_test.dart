import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/customers/customers_controller.dart';
import 'package:sales_sector_frontend/core/themes/sales_core_theme.dart';
import 'package:sales_sector_frontend/repositories/customers_repository.dart';
import 'package:sales_sector_frontend/ui/screens/customers/customers_screen.dart'
    hide CustomerAddress;

class _FakeCustomersRepository implements CustomersRepository {
  final List<CustomerProfile> _customers = [
    const CustomerProfile(
      id: 'c9a1f482-8e1b-4d21-9c20-000000001042',
      tenantId: 'tenant',
      companyId: 'company',
      customerCode: 'CUST-1042',
      customerRef: 'CUST-1042',
      name: 'Al-Nukhba Trading & Contracting Co.',
      defaultCurrency: 'YER',
      paymentTermsDays: 30,
      status: 'Active',
      addresses: [
        CustomerAddress(
          id: 'addr-1042',
          addressType: 'billing',
          line1: 'Sanaa — South 60th St',
          city: 'Sanaa',
          countryCode: 'YE',
          isBillingDefault: true,
        ),
      ],
    ),
    const CustomerProfile(
      id: 'b4d891c3-7a02-4be6-9201-000000001041',
      tenantId: 'tenant',
      companyId: 'company',
      customerCode: 'CUST-1041',
      customerRef: 'CUST-1041',
      name: 'Al-Ufuq Industrial Supplies Est.',
      defaultCurrency: 'SAR',
      paymentTermsDays: 45,
      status: 'Suspended',
      addresses: [
        CustomerAddress(
          id: 'addr-1041',
          addressType: 'billing',
          line1: 'Aden — Free Zone, Block 4',
          city: 'Aden',
          countryCode: 'YE',
          isBillingDefault: true,
        ),
      ],
    ),
  ];

  @override
  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  }) async {
    var items = _customers;
    if (query != null && query.isNotEmpty) {
      final normalized = query.toLowerCase();
      items = items
          .where(
            (item) =>
                item.customerCode.toLowerCase().contains(normalized) ||
                item.name.toLowerCase().contains(normalized),
          )
          .toList();
    }
    if (status != null && status.isNotEmpty) {
      items = items
          .where((item) => item.status.toLowerCase() == status.toLowerCase())
          .toList();
    }
    return ApiSuccess(
      PageResult<CustomerProfile>(
        page: page,
        pageSize: pageSize,
        total: items.length,
        items: items,
      ),
    );
  }

  @override
  Future<ApiResult<CustomerProfile>> get(
    String id, {
    RequestContext? context,
  }) async {
    CustomerProfile? customer;
    for (final item in _customers) {
      if (item.id == id) {
        customer = item;
        break;
      }
    }
    return customer == null
        ? ApiFailure(ResourceError('Customer not found'))
        : ApiSuccess(customer);
  }

  @override
  Future<ApiResult<CustomerProfile>> create(
    CreateCustomerRequest request, {
    RequestContext? context,
  }) async {
    final customer = CustomerProfile(
      id: 'c9a1f482-0000-0000-0000-000000009999',
      tenantId: '',
      companyId: '',
      customerCode: request.customerCode,
      customerRef: request.customerRef,
      name: request.name,
      defaultCurrency: request.defaultCurrency,
      paymentTermsDays: request.paymentTermsDays,
      status: 'Active',
      addresses: request.address == null ? const [] : [request.address!],
    );
    _customers.insert(0, customer);
    return ApiSuccess(customer);
  }

  @override
  Future<ApiResult<CustomerProfile>> changeStatus(
    String id,
    String status, {
    RequestContext? context,
  }) async {
    final index = _customers.indexWhere((item) => item.id == id);
    if (index < 0) {
      return ApiFailure(ResourceError('Customer not found'));
    }
    final current = _customers[index];
    final updated = CustomerProfile(
      id: current.id,
      tenantId: current.tenantId,
      companyId: current.companyId,
      customerCode: current.customerCode,
      customerRef: current.customerRef,
      name: current.name,
      defaultCurrency: current.defaultCurrency,
      paymentTermsDays: current.paymentTermsDays,
      status: status,
      addresses: current.addresses,
    );
    _customers[index] = updated;
    return ApiSuccess(updated);
  }
}

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('searches customers by name/code and opens UUID detail route', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    final controller = CustomersController(
      repository: _FakeCustomersRepository(),
    );
    final router = _router(controller);
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'مؤهل للفوترة: يوجد عنوان افتراضي للفوترة (IsBillingDefault) ضمن Addresses[].',
      ),
      findsNothing,
    );
    expect(find.text('Billing eligibility'), findsOneWidget);
    expect(
      find.text(
        'Eligible for billing: an address in Addresses[] is marked IsBillingDefault.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'CUST-1042');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Al-Nukhba Trading & Contracting Co.'), findsWidgets);

    const uuid = 'b4d891c3-7a02-4be6-9201-000000001041';
    await tester.enterText(find.byType(TextField), 'Al-Ufuq');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Al-Ufuq Industrial Supplies Est.'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/customers');

    await tester.tap(find.text('Al-Ufuq Industrial Supplies Est.'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/customers/$uuid');
    expect(find.text('Aden — Free Zone, Block 4'), findsOneWidget);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('confirms changes to suspended status', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    final controller = CustomersController(
      repository: _FakeCustomersRepository(),
    );
    await tester.pumpWidget(_app(_router(controller)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Change status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suspended').last);
    await tester.pumpAndSettle();

    expect(find.text('Confirm customer status'), findsOneWidget);
    expect(
      find.text(
        'Changing the status to Suspended will prevent creating new quotations or sales orders for this customer.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Change status').last);
    await tester.pumpAndSettle();
    expect(find.text('Suspended'), findsWidgets);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('hides create and status changes when permissions are absent', (
    tester,
  ) async {
    final controller = CustomersController(
      repository: _FakeCustomersRepository(),
    );
    final router = _router(
      controller,
      canCreate: false,
      canChangeStatus: false,
    );
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    expect(find.text('Create customer'), findsNothing);
    expect(find.byTooltip('Change status'), findsNothing);
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('guards closing a dirty create-customer drawer', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    final controller = CustomersController(
      repository: _FakeCustomersRepository(),
    );
    await tester.pumpWidget(_app(_router(controller)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create customer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'New customer');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Discard customer draft?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Create customer'), findsWidgets);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard draft'));
    await tester.pumpAndSettle();
    expect(find.text('Discard customer draft?'), findsNothing);
    expect(find.text('Al-Nukhba Trading & Contracting Co.'), findsWidgets);
    await tester.binding.setSurfaceSize(null);
  });
}

GoRouter _router(
  CustomersController controller, {
  bool canCreate = true,
  bool canChangeStatus = true,
}) => GoRouter(
  initialLocation: '/customers',
  routes: [
    GoRoute(
      path: '/customers',
      builder: (context, state) => Scaffold(
        body: CustomersScreen(
          controller: controller,
          canCreate: canCreate,
          canChangeStatus: canChangeStatus,
        ),
      ),
    ),
    GoRoute(
      path: '/customers/:id',
      builder: (context, state) => Scaffold(
        body: CustomersScreen(
          initialCustomerId: state.pathParameters['id'],
          controller: controller,
          canCreate: canCreate,
          canChangeStatus: canChangeStatus,
        ),
      ),
    ),
    GoRoute(
      path: '/quotations',
      builder: (context, state) => const Text('Quotation destination'),
    ),
    GoRoute(
      path: '/orders',
      builder: (context, state) => const Text('Order destination'),
    ),
  ],
);

Widget _app(GoRouter router) => MaterialApp.router(
  theme: const SalesCoreTheme().light,
  routerConfig: router,
);
