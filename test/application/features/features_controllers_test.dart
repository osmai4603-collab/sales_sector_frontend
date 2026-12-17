import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/application/core/application_core.dart';
import 'package:sales_sector_frontend/application/models/models.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';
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

class _LifecycleQuotationsRepository implements QuotationsRepository {
  Quotation quotation = Quotation(
    id: 'quotation-1',
    tenantId: 'tenant-1',
    companyId: 'company-1',
    customerId: 'customer-1',
    quotationNumber: 'QT-2026-00001',
    status: QuotationStatus.draft,
    issueDate: DateTime.utc(2026, 1, 1),
    validUntil: DateTime.utc(2027, 1, 1),
    currency: 'YER',
    subtotal: '100',
    discountTotal: '0',
    taxTotal: '0',
    total: '100',
    lines: const [
      QuotationLine(
        id: 'line-1',
        productId: 'product-1',
        quantity: '1',
        unitPrice: '100',
        lineTotal: '100',
      ),
    ],
  );

  Quotation _copy({required String status, String? convertedOrderId}) =>
      Quotation(
        id: quotation.id,
        tenantId: quotation.tenantId,
        companyId: quotation.companyId,
        customerId: quotation.customerId,
        quotationNumber: quotation.quotationNumber,
        status: status,
        issueDate: quotation.issueDate,
        validUntil: quotation.validUntil,
        currency: quotation.currency,
        subtotal: quotation.subtotal,
        discountTotal: quotation.discountTotal,
        taxTotal: quotation.taxTotal,
        total: quotation.total,
        lines: quotation.lines,
        convertedOrderId: convertedOrderId,
      );

  @override
  Future<ApiResult<PageResult<Quotation>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<Quotation>(
      page: page,
      pageSize: pageSize,
      total: 1,
      items: [quotation],
    ),
  );

  @override
  Future<ApiResult<Quotation>> get(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(quotation);

  @override
  Future<ApiResult<Quotation>> create(
    CreateQuotationRequest request, {
    RequestContext? context,
  }) async {
    quotation = _copy(status: QuotationStatus.draft);
    return ApiSuccess(quotation);
  }

  @override
  Future<ApiResult<Quotation>> update(
    String id,
    CreateQuotationRequest request, {
    RequestContext? context,
  }) async => ApiSuccess(quotation);

  @override
  Future<ApiResult<Quotation>> confirm(
    String id, {
    RequestContext? context,
  }) async {
    if (quotation.status != QuotationStatus.draft &&
        quotation.status != QuotationStatus.sent) {
      return const ApiFailure(
        ConflictError(
          'Invalid quotation state',
          code: 'ErrInvalidQuotationTransition',
        ),
      );
    }
    quotation = _copy(status: QuotationStatus.confirmed);
    return ApiSuccess(quotation);
  }

  @override
  Future<ApiResult<Quotation>> send(
    String id, {
    RequestContext? context,
  }) async {
    quotation = _copy(status: QuotationStatus.sent);
    return ApiSuccess(quotation);
  }

  @override
  Future<ApiResult<Quotation>> reject(
    String id, {
    RequestContext? context,
  }) async {
    quotation = _copy(status: QuotationStatus.cancelled);
    return ApiSuccess(quotation);
  }

  @override
  Future<ApiResult<Quotation>> cancel(
    String id, {
    RequestContext? context,
  }) async {
    quotation = _copy(status: QuotationStatus.cancelled);
    return ApiSuccess(quotation);
  }

  @override
  Future<ApiResult<Quotation>> convert(
    String id, {
    RequestContext? context,
  }) async {
    if (quotation.status != QuotationStatus.confirmed) {
      return const ApiFailure(
        ConflictError(
          'Invalid quotation state',
          code: 'ErrInvalidQuotationTransition',
        ),
      );
    }
    quotation = _copy(
      status: QuotationStatus.converted,
      convertedOrderId: 'order-1',
    );
    return ApiSuccess(quotation);
  }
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

class _LifecycleReturnsRepository implements ReturnsRepository {
  SalesReturn returnRecord = const SalesReturn(
    id: 'return-1',
    originalInvoiceId: 'invoice-1',
    deliveryId: 'delivery-1',
    returnNumber: 'RET-TEST-1',
    status: ReturnStatus.requested,
    reason: 'Damaged packaging',
    lines: [],
  );

  @override
  Future<ApiResult<PageResult<SalesReturn>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<SalesReturn>(
      page: page,
      pageSize: pageSize,
      total: 1,
      items: [returnRecord],
    ),
  );

  @override
  Future<ApiResult<SalesReturn>> get(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(returnRecord);

  @override
  Future<ApiResult<SalesReturn>> request(
    SalesReturn request, {
    RequestContext? context,
  }) async {
    returnRecord = SalesReturn(
      id: 'return-1',
      originalInvoiceId: request.originalInvoiceId,
      deliveryId: request.deliveryId,
      returnNumber: 'RET-TEST-1',
      status: ReturnStatus.requested,
      reason: request.reason,
      lines: request.lines,
    );
    return ApiSuccess(returnRecord);
  }

  @override
  Future<ApiResult<SalesReturn>> approve(
    String id, {
    RequestContext? context,
  }) async {
    returnRecord = const SalesReturn(
      id: 'return-1',
      originalInvoiceId: 'invoice-1',
      deliveryId: 'delivery-1',
      returnNumber: 'RET-TEST-1',
      status: ReturnStatus.approved,
      reason: 'Damaged packaging',
      lines: [],
    );
    return ApiSuccess(returnRecord);
  }

  @override
  Future<ApiResult<SalesReturn>> inspect(
    String id, {
    RequestContext? context,
  }) async {
    returnRecord = const SalesReturn(
      id: 'return-1',
      originalInvoiceId: 'invoice-1',
      deliveryId: 'delivery-1',
      returnNumber: 'RET-TEST-1',
      status: ReturnStatus.inspected,
      reason: 'Damaged packaging',
      lines: [],
    );
    return ApiSuccess(returnRecord);
  }

  @override
  Future<ApiResult<SalesReturn>> complete(
    String id, {
    RequestContext? context,
  }) async {
    returnRecord = const SalesReturn(
      id: 'return-1',
      originalInvoiceId: 'invoice-1',
      deliveryId: 'delivery-1',
      returnNumber: 'RET-TEST-1',
      status: ReturnStatus.completed,
      reason: 'Damaged packaging',
      lines: [],
    );
    return ApiSuccess(returnRecord);
  }

  @override
  Future<ApiResult<SalesReturn>> reject(
    String id, {
    RequestContext? context,
  }) async => ApiSuccess(returnRecord);
}

class _PricingRepositoryStub implements PricingRepository {
  @override
  Future<ApiResult<PricingBreakdown>> quote(
    PricingRequest request, {
    RequestContext? context,
  }) async => const ApiSuccess(
    PricingBreakdown(
      currency: 'YER',
      subtotal: '100.00',
      lineDiscountTotal: '5.00',
      documentDiscountTotal: '0',
      taxTotal: '5.00',
      total: '100.00',
      lines: [],
      requiresDiscountApproval: true,
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReportsRepositoryStub implements ReportsRepository {
  @override
  Future<ApiResult<SalesSummary>> salesSummary({
    required DateTime from,
    required DateTime to,
    RequestContext? context,
  }) async => const ApiSuccess(
    SalesSummary(
      tenantId: 'tenant',
      companyId: 'company',
      amount: '12500',
      quantity: '8',
      operational: true,
      fromDate: '2026-12-01',
      toDate: '2026-12-11',
    ),
  );

  @override
  Future<ApiResult<FulfillmentBacklog>> fulfillmentBacklog({
    RequestContext? context,
  }) async => const ApiSuccess(
    FulfillmentBacklog(
      tenantId: 'tenant',
      companyId: 'company',
      pendingDeliveries: 3,
      pendingInvoices: 2,
      operational: true,
    ),
  );

  @override
  Future<ApiResult<List<CommercialAging>>> commercialAging({
    int page = 1,
    int pageSize = 50,
    RequestContext? context,
  }) async => const ApiSuccess([
    CommercialAging(
      tenantId: 'tenant',
      companyId: 'company',
      invoiceId: 'INV-001',
      openAmount: '12500',
      asOf: '2026-12-11',
      ageDays: 45,
      operational: true,
      source: 'receivables',
    ),
  ]);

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

  test(
    'quotations lifecycle creates, confirms, and converts through fake repository',
    () async {
      final repository = _LifecycleQuotationsRepository();
      final controller = QuotationsController(repository: repository);
      final places = 0;
      final input = CreateQuotationInput(
        customerId: 'customer-1',
        currency: 'YER',
        issueDate: DateTime.utc(2026, 1, 1),
        validUntil: DateTime.utc(2027, 1, 1),
        lines: [
          QuotationLineViewModel(
            productId: 'product-1',
            quantity: DecimalMoney.fromMinorUnits(BigInt.one, places: places),
            unitPrice: DecimalMoney.fromMinorUnits(
              BigInt.from(100),
              places: places,
            ),
            lineDiscountPct: DecimalMoney.zero(places: places),
            taxRate: DecimalMoney.zero(places: places),
            lineTotal: DecimalMoney.fromMinorUnits(
              BigInt.from(100),
              places: places,
            ),
          ),
        ],
      );

      expect(
        await controller.create(input),
        isA<CommandSuccess<QuotationViewModel>>(),
      );
      expect(
        await controller.confirm(repository.quotation.id),
        isA<CommandSuccess<QuotationViewModel>>(),
      );
      expect(repository.quotation.status, QuotationStatus.confirmed);
      expect(
        await controller.convert(repository.quotation.id),
        isA<CommandSuccess<QuotationViewModel>>(),
      );
      expect(repository.quotation.status, QuotationStatus.converted);
      expect(repository.quotation.convertedOrderId, 'order-1');
    },
  );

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

  test(
    'returns lifecycle creates, approves, inspects, and completes',
    () async {
      final repository = _LifecycleReturnsRepository();
      final controller = ReturnsController(repository: repository);
      const places = 0;
      final input = SalesReturnViewModel(
        id: '',
        status: ReturnStatus.requested,
        reason: 'Damaged packaging',
        originalInvoiceId: 'invoice-1',
        deliveryId: 'delivery-1',
        lines: [
          ReturnLineViewModel(
            quantity: DecimalMoney.fromMinorUnits(BigInt.one, places: places),
            unitPrice: DecimalMoney.zero(places: places),
            discount: DecimalMoney.zero(places: places),
            taxRate: DecimalMoney.zero(places: places),
            netAmount: DecimalMoney.zero(places: places),
          ),
        ],
      );

      expect(
        await controller.request(input),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(repository.returnRecord.status, ReturnStatus.requested);
      expect(
        await controller.approve(repository.returnRecord.id),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(repository.returnRecord.status, ReturnStatus.approved);
      expect(
        await controller.inspect(repository.returnRecord.id),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(repository.returnRecord.status, ReturnStatus.inspected);
      expect(
        await controller.complete(repository.returnRecord.id),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(repository.returnRecord.status, ReturnStatus.completed);

      await controller.get(repository.returnRecord.id);
      expect(controller.detailState, isA<AsyncSuccess<SalesReturnViewModel>>());
    },
  );

  test('pricing controller can be constructed and closed', () {
    final controller = PricingController(repository: _PricingRepositoryStub());
    expect(controller.state, isA<AsyncInitial>());
    controller.close();
  });

  test('pricing controller publishes server quote breakdown', () async {
    final controller = PricingController(repository: _PricingRepositoryStub());
    final state = await controller.quote(
      PricingRequestViewModel(
        currency: 'YER',
        lines: [
          PricingLineInputViewModel(
            productId: 'p1',
            quantity: DecimalMoney.parse('10', places: 2),
            unitPrice: DecimalMoney.parse('10', places: 2),
            lineDiscountPct: DecimalMoney.zero(),
            taxRate: DecimalMoney.parse('5', places: 2),
          ),
        ],
        documentDiscountPct: DecimalMoney.zero(),
        maxRoleDiscountPct: DecimalMoney.zero(),
      ),
    );

    expect(state, isA<AsyncSuccess<PricingBreakdownViewModel>>());
    final success = state as AsyncSuccess<PricingBreakdownViewModel>;
    expect(success.data.total.roundToPlaces(2).toPlainString(), '100.00');
    expect(success.data.requiresDiscountApproval, isTrue);
    await controller.close();
  });

  test('reports controller can be constructed and closed', () {
    final controller = ReportsController(repository: _ReportsRepositoryStub());
    expect(controller.state, isA<AsyncInitial>());
    controller.close();
  });

  test('reports controller loads sales summary and commercial aging', () async {
    final controller = ReportsController(repository: _ReportsRepositoryStub());

    final summary = await controller.loadSalesSummary(
      from: DateTime.utc(2026, 12, 1),
      to: DateTime.utc(2026, 12, 11),
    );
    expect(summary, isA<AsyncSuccess<SalesSummaryViewModel>>());
    final summaryData = (summary as AsyncSuccess<SalesSummaryViewModel>).data;
    expect(summaryData.amount.toPlainString(), '12500.000000');
    expect(summaryData.quantity.toPlainString(), '8.000000');

    final aging = await controller.loadCommercialAging(page: 1, pageSize: 50);
    expect(aging, isA<AsyncSuccess<List<CommercialAgingViewModel>>>());
    final agingData =
        (aging as AsyncSuccess<List<CommercialAgingViewModel>>).data;
    expect(agingData.single.openAmount.toPlainString(), '12500.000000');

    await controller.close();
  });
}
