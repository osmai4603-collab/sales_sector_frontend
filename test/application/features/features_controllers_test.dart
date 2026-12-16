import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/application/core/application_core.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';

class _EmptyCustomersRepository implements CustomersRepository {
  @override
  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<CustomerProfile>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyCatalogRepository implements CatalogRepository {
  @override
  Future<ApiResult<List<SellableItem>>> listProducts({
    RequestContext? context,
  }) async => const ApiSuccess(<SellableItem>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyQuotationsRepository implements QuotationsRepository {
  @override
  Future<ApiResult<PageResult<Quotation>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<Quotation>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyOrdersRepository implements OrdersRepository {
  @override
  Future<ApiResult<PageResult<SalesOrder>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<SalesOrder>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyFulfillmentRepository implements FulfillmentRepository {
  @override
  Future<ApiResult<PageResult<Delivery>>> list({
    int page = 1,
    int pageSize = 20,
    String? orderId,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<Delivery>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyInvoicingRepository implements InvoicingRepository {
  @override
  Future<ApiResult<PageResult<SalesInvoice>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<SalesInvoice>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyPaymentsRepository implements PaymentsRepository {
  @override
  Future<ApiResult<PageResult<Payment>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<Payment>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyReturnsRepository implements ReturnsRepository {
  @override
  Future<ApiResult<PageResult<SalesReturn>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => const ApiSuccess(
    PageResult<SalesReturn>(page: 1, pageSize: 20, total: 0, items: []),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PricingRepositoryStub implements PricingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReportsRepositoryStub implements ReportsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('customers controller publishes empty paged state', () async {
    final controller = CustomersController(
      repository: _EmptyCustomersRepository(),
    );
    await controller.load();
    expect(controller.state, isA<PagedEmpty>());
  });

  test('catalog controller publishes empty async state', () async {
    final controller = CatalogController(repository: _EmptyCatalogRepository());
    await controller.load();
    expect(controller.state, isA<AsyncEmpty>());
  });

  test('quotations controller publishes empty paged state', () async {
    final controller = QuotationsController(
      repository: _EmptyQuotationsRepository(),
    );
    await controller.load();
    expect(controller.state, isA<PagedEmpty>());
  });

  test('orders controller publishes empty paged state', () async {
    final controller = OrdersController(repository: _EmptyOrdersRepository());
    await controller.load();
    expect(controller.state, isA<PagedEmpty>());
  });

  test('fulfillment controller publishes empty paged state', () async {
    final controller = FulfillmentController(
      repository: _EmptyFulfillmentRepository(),
    );
    await controller.load();
    expect(controller.state, isA<PagedEmpty>());
  });

  test('invoicing controller publishes empty paged state', () async {
    final controller = InvoicingController(
      repository: _EmptyInvoicingRepository(),
    );
    await controller.load();
    expect(controller.state, isA<PagedEmpty>());
  });

  test('payments controller publishes empty paged state', () async {
    final controller = PaymentsController(
      repository: _EmptyPaymentsRepository(),
    );
    await controller.load();
    expect(controller.state, isA<PagedEmpty>());
  });

  test('returns controller publishes empty paged state', () async {
    final controller = ReturnsController(repository: _EmptyReturnsRepository());
    await controller.load();
    expect(controller.state, isA<PagedEmpty>());
  });

  test('pricing controller can be constructed and closed', () {
    final controller = PricingController(repository: _PricingRepositoryStub());
    expect(controller.state, isA<AsyncInitial>());
    controller.close();
  });

  test('reports controller can be constructed and closed', () {
    final controller = ReportsController(repository: _ReportsRepositoryStub());
    expect(controller.state, isA<AsyncInitial>());
    controller.close();
  });
}
