import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';

import 'package:sales_sector_frontend/application/features/features.dart';
import 'package:sales_sector_frontend/application/core/application_core.dart';
import 'package:sales_sector_frontend/application/models/models.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';
import 'package:sales_sector_frontend/repositories/repositories.dart';

class _O2CBackend {
  bool customerActive = true;
  bool catalogSellable = true;
  QuotationStatusState quotation = QuotationStatusState.draft;
  String orderStatus = OrderStatus.draft;
  String fulfillmentStatus = FulfillmentStatus.notStarted;
  String invoicingStatus = InvoicingStatus.notInvoiced;
  String paymentStatus = PaymentStatus.unpaid;
  String invoiceCommercialStatus = CommercialStatus.draft;
  String invoiceAccountingStatus = AccountingStatus.pending;
  String returnStatus = ReturnStatus.requested;
  int allocatedAmount = 0;
}

enum QuotationStatusState { draft, confirmed, converted }

class _CustomersRepository implements CustomersRepository {
  const _CustomersRepository(this.backend);
  final _O2CBackend backend;

  @override
  Future<ApiResult<PageResult<CustomerProfile>>> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<CustomerProfile>(
      page: page,
      pageSize: pageSize,
      total: backend.customerActive ? 1 : 0,
      items: backend.customerActive
          ? const [
              CustomerProfile(
                id: 'customer-1',
                tenantId: 'tenant-1',
                companyId: 'company-1',
                customerCode: 'C-001',
                customerRef: 'REF-001',
                name: 'O2C Customer',
                defaultCurrency: 'YER',
                paymentTermsDays: 30,
                status: CustomerStatus.active,
              ),
            ]
          : const [],
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CatalogRepository implements CatalogRepository {
  const _CatalogRepository(this.backend);
  final _O2CBackend backend;

  @override
  Future<ApiResult<List<SellableItem>>> listProducts({
    RequestContext? context,
  }) async => ApiSuccess(
    backend.catalogSellable
        ? const [
            SellableItem(
              id: 'product-1',
              tenantId: 'tenant-1',
              companyId: 'company-1',
              sku: 'SKU-001',
              itemRef: 'ITEM-001',
              name: 'O2C Product',
              itemType: 'PRODUCT',
              baseUomId: 'uom-1',
              isSellable: true,
            ),
          ]
        : const <SellableItem>[],
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _QuotationsRepository implements QuotationsRepository {
  const _QuotationsRepository(this.backend);
  final _O2CBackend backend;

  Quotation get quotation => Quotation(
    id: 'quotation-1',
    tenantId: 'tenant-1',
    companyId: 'company-1',
    customerId: 'customer-1',
    quotationNumber: 'QT-2026-00001',
    status: switch (backend.quotation) {
      QuotationStatusState.draft => QuotationStatus.draft,
      QuotationStatusState.confirmed => QuotationStatus.confirmed,
      QuotationStatusState.converted => QuotationStatus.converted,
    },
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
    convertedOrderId: backend.quotation == QuotationStatusState.converted
        ? 'order-1'
        : null,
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
  Future<ApiResult<Quotation>> create(
    CreateQuotationRequest request, {
    RequestContext? context,
  }) async {
    backend.quotation = QuotationStatusState.draft;
    return ApiSuccess(quotation);
  }

  @override
  Future<ApiResult<Quotation>> confirm(
    String id, {
    RequestContext? context,
  }) async {
    backend.quotation = QuotationStatusState.confirmed;
    return ApiSuccess(quotation);
  }

  @override
  Future<ApiResult<Quotation>> convert(
    String id, {
    RequestContext? context,
  }) async {
    backend.quotation = QuotationStatusState.converted;
    return ApiSuccess(quotation);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OrdersRepository implements OrdersRepository {
  const _OrdersRepository(this.backend);
  final _O2CBackend backend;

  SalesOrder get order => SalesOrder(
    id: 'order-1',
    customerId: 'customer-1',
    orderNumber: 'SO-2026-00001',
    currency: 'YER',
    orderStatus: backend.orderStatus,
    fulfillmentStatus: backend.fulfillmentStatus,
    invoicingStatus: backend.invoicingStatus,
    paymentStatus: backend.paymentStatus,
    invoicingPolicy: InvoicingPolicy.delivered,
    subtotal: '100',
    taxTotal: '0',
    total: '100',
    lines: const [
      OrderLine(
        id: 'order-line-1',
        productId: 'product-1',
        orderedQuantity: '1',
        deliveredQuantity: '0',
        invoicedQuantity: '0',
        unitPrice: '100',
        netAmount: '100',
      ),
    ],
    approvals: const [
      OrderApproval(
        id: 'approval-1',
        approvalType: 'CREDIT',
        status: 'Pending',
        requestedBy: 'creator-1',
        decidedBy: '',
      ),
    ],
  );

  @override
  Future<ApiResult<PageResult<SalesOrder>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<SalesOrder>(
      page: page,
      pageSize: pageSize,
      total: 1,
      items: [order],
    ),
  );

  @override
  Future<ApiResult<SalesOrder>> create(
    SalesOrder request, {
    RequestContext? context,
  }) async => ApiSuccess(order);

  @override
  Future<ApiResult<SalesOrder>> approve(
    String id,
    ApproveOrderRequest request, {
    RequestContext? context,
  }) async {
    if (request.decidedBy == request.requestedBy) {
      return ApiFailure(
        const ConflictError(
          'Segregation of duties: requester cannot approve',
          code: 'ErrSodViolation',
        ),
      );
    }
    return ApiSuccess(
      SalesOrder(
        id: order.id,
        customerId: order.customerId,
        orderNumber: order.orderNumber,
        currency: order.currency,
        orderStatus: order.orderStatus,
        fulfillmentStatus: order.fulfillmentStatus,
        invoicingStatus: order.invoicingStatus,
        paymentStatus: order.paymentStatus,
        invoicingPolicy: order.invoicingPolicy,
        subtotal: order.subtotal,
        taxTotal: order.taxTotal,
        total: order.total,
        lines: order.lines,
        approvals: const [
          OrderApproval(
            id: 'approval-1',
            approvalType: 'CREDIT',
            status: 'Approved',
            requestedBy: 'creator-1',
            decidedBy: 'approver-1',
          ),
        ],
      ),
    );
  }

  @override
  Future<ApiResult<SalesOrder>> confirm(
    String id, {
    RequestContext? context,
  }) async {
    backend.orderStatus = OrderStatus.confirmed;
    return ApiSuccess(order);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FulfillmentRepository implements FulfillmentRepository {
  const _FulfillmentRepository(this.backend);
  final _O2CBackend backend;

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
  Future<ApiResult<Delivery>> record(
    String orderId,
    RecordDeliveryRequest request, {
    RequestContext? context,
  }) async {
    backend.fulfillmentStatus = FulfillmentStatus.completed;
    return ApiSuccess(
      Delivery(
        id: 'delivery-1',
        orderId: orderId,
        deliveryNumber: 'DEL-2026-00001',
        status: DeliveryStatus.recorded,
        lines: request.delivery.lines,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _InvoicingRepository implements InvoicingRepository {
  const _InvoicingRepository(this.backend);
  final _O2CBackend backend;

  SalesInvoice get invoice => SalesInvoice(
    id: 'invoice-1',
    customerId: 'customer-1',
    orderId: 'order-1',
    invoiceNumber: 'INV-2026-00001',
    currency: 'YER',
    commercialStatus: backend.invoiceCommercialStatus,
    accountingStatus: backend.invoiceAccountingStatus,
    subtotal: '100',
    total: '100',
    createdBy: 'creator-1',
    lines: const [
      InvoiceLine(
        id: 'invoice-line-1',
        orderLineId: 'order-line-1',
        productId: 'product-1',
        quantity: '1',
        unitPrice: '100',
        netAmount: '100',
      ),
    ],
  );

  @override
  Future<ApiResult<PageResult<SalesInvoice>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<SalesInvoice>(
      page: page,
      pageSize: pageSize,
      total: 1,
      items: [invoice],
    ),
  );

  @override
  Future<ApiResult<SalesInvoice>> create(
    CreateInvoiceRequest request, {
    RequestContext? context,
  }) async {
    backend.invoicingStatus = InvoicingStatus.fullyInvoiced;
    return ApiSuccess(invoice);
  }

  @override
  Future<ApiResult<SalesInvoice>> approve(
    String id,
    ApproveInvoiceRequest request, {
    RequestContext? context,
  }) async {
    if (request.approverId == 'creator-1') {
      return ApiFailure(
        const ConflictError(
          'Segregation of duties: invoice creator cannot approve',
          code: 'ErrSodViolation',
        ),
      );
    }
    backend.invoiceCommercialStatus = CommercialStatus.approved;
    backend.invoiceAccountingStatus = AccountingStatus.accepted;
    return ApiSuccess(invoice);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PaymentsRepository implements PaymentsRepository {
  const _PaymentsRepository(this.backend);
  final _O2CBackend backend;

  @override
  Future<ApiResult<PageResult<Payment>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) async => ApiSuccess(
    PageResult<Payment>(
      page: page,
      pageSize: pageSize,
      total: backend.allocatedAmount == 100 ? 1 : 0,
      items: backend.allocatedAmount == 100
          ? const [
              Payment(
                id: 'payment-1',
                customerId: 'customer-1',
                amount: '100',
                currency: 'YER',
              ),
            ]
          : const [],
    ),
  );

  @override
  Future<ApiResult<Payment>> record(
    Payment request, {
    RequestContext? context,
  }) async => ApiSuccess(
    Payment(
      id: 'payment-1',
      customerId: request.customerId,
      amount: request.amount,
      currency: request.currency,
    ),
  );

  @override
  Future<ApiResult<Payment>> allocate(
    String paymentId,
    AllocatePaymentRequest request, {
    RequestContext? context,
  }) async {
    backend.allocatedAmount = int.parse(request.amount);
    backend.paymentStatus = backend.allocatedAmount == 100
        ? PaymentStatus.paid
        : PaymentStatus.partial;
    return ApiSuccess(
      Payment(
        id: paymentId,
        customerId: 'customer-1',
        amount: '100',
        currency: 'YER',
        allocations: [
          PaymentAllocation(
            invoiceId: request.invoiceId,
            allocatedAmount: request.amount,
          ),
        ],
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReturnsRepository implements ReturnsRepository {
  const _ReturnsRepository(this.backend);
  final _O2CBackend backend;

  SalesReturn get returnRecord => SalesReturn(
    id: 'return-1',
    originalInvoiceId: 'invoice-1',
    deliveryId: 'delivery-1',
    returnNumber: 'RET-2026-00001',
    status: backend.returnStatus,
    reason: 'Damaged item',
    lines: const [],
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
  Future<ApiResult<SalesReturn>> request(
    SalesReturn request, {
    RequestContext? context,
  }) async {
    backend.returnStatus = ReturnStatus.requested;
    return ApiSuccess(returnRecord);
  }

  @override
  Future<ApiResult<SalesReturn>> approve(
    String id, {
    RequestContext? context,
  }) async {
    backend.returnStatus = ReturnStatus.approved;
    return ApiSuccess(returnRecord);
  }

  @override
  Future<ApiResult<SalesReturn>> inspect(
    String id, {
    RequestContext? context,
  }) async {
    backend.returnStatus = ReturnStatus.inspected;
    return ApiSuccess(returnRecord);
  }

  @override
  Future<ApiResult<SalesReturn>> complete(
    String id, {
    RequestContext? context,
  }) async {
    backend.returnStatus = ReturnStatus.completed;
    return ApiSuccess(returnRecord);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'complete Order-to-Cash cycle keeps documents and balances consistent',
    () async {
      const places = 0;
      DecimalMoney money(int value) =>
          DecimalMoney.fromMinorUnits(BigInt.from(value), places: places);
      final backend = _O2CBackend();

      final customers = CustomersController(
        repository: _CustomersRepository(backend),
      );
      await customers.load();
      expect(customers.state, isA<PagedSuccess>());

      final catalog = CatalogController(
        repository: _CatalogRepository(backend),
      );
      await catalog.load();
      expect(catalog.state, isA<AsyncSuccess>());

      final quotations = QuotationsController(
        repository: _QuotationsRepository(backend),
      );
      final quotationInput = CreateQuotationInput(
        customerId: 'customer-1',
        currency: 'YER',
        issueDate: DateTime.utc(2026, 1, 1),
        validUntil: DateTime.utc(2027, 1, 1),
        lines: [
          QuotationLineViewModel(
            productId: 'product-1',
            quantity: money(1),
            unitPrice: money(100),
            lineDiscountPct: money(0),
            taxRate: money(0),
            lineTotal: money(100),
          ),
        ],
      );
      expect(
        await quotations.create(quotationInput),
        isA<CommandSuccess<QuotationViewModel>>(),
      );
      final quotationRepository = _QuotationsRepository(backend);
      quotations.close();
      final quotationLifecycle = QuotationsController(
        repository: quotationRepository,
      );
      expect(
        await quotationLifecycle.confirm('quotation-1'),
        isA<CommandSuccess<QuotationViewModel>>(),
      );
      expect(
        await quotationLifecycle.convert('quotation-1'),
        isA<CommandSuccess<QuotationViewModel>>(),
      );
      expect(backend.quotation, QuotationStatusState.converted);

      final orders = OrdersController(repository: _OrdersRepository(backend));
      final orderInput = SalesOrderViewModel(
        id: '',
        customerId: 'customer-1',
        orderNumber: '',
        currency: 'YER',
        orderStatus: OrderStatus.draft,
        fulfillmentStatus: FulfillmentStatus.notStarted,
        invoicingStatus: InvoicingStatus.notInvoiced,
        paymentStatus: PaymentStatus.unpaid,
        invoicingPolicy: InvoicingPolicy.delivered,
        version: 1,
        subtotal: money(100),
        discountTotal: money(0),
        taxTotal: money(0),
        total: money(100),
        lines: [
          OrderLineViewModel(
            productId: 'product-1',
            orderedQuantity: money(1),
            deliveredQuantity: money(0),
            invoicedQuantity: money(0),
            unitPrice: money(100),
            lineDiscountPct: money(0),
            taxRate: money(0),
            netAmount: money(100),
          ),
        ],
        approvals: const [],
        snapshotLocked: false,
      );
      expect(
        await orders.create(orderInput),
        isA<CommandSuccess<SalesOrderViewModel>>(),
      );
      expect(
        await orders.approve(
          id: 'order-1',
          approvalType: 'CREDIT',
          requestedBy: 'creator-1',
          decidedBy: 'creator-1',
        ),
        isA<CommandFailure<SalesOrderViewModel>>(),
      );
      expect(
        await orders.approve(
          id: 'order-1',
          approvalType: 'CREDIT',
          requestedBy: 'creator-1',
          decidedBy: 'approver-1',
        ),
        isA<CommandSuccess<SalesOrderViewModel>>(),
      );
      expect(
        await orders.confirm('order-1'),
        isA<CommandSuccess<SalesOrderViewModel>>(),
      );
      expect(backend.orderStatus, OrderStatus.confirmed);

      final fulfillment = FulfillmentController(
        repository: _FulfillmentRepository(backend),
      );
      expect(
        await fulfillment.record(
          'order-1',
          DeliveryViewModel(
            orderId: 'order-1',
            lines: [
              DeliveryLineViewModel(
                orderLineId: 'order-line-1',
                quantity: money(1),
              ),
            ],
          ),
        ),
        isA<CommandSuccess<DeliveryViewModel>>(),
      );
      expect(backend.fulfillmentStatus, FulfillmentStatus.completed);

      final invoicing = InvoicingController(
        repository: _InvoicingRepository(backend),
      );
      final invoice = SalesInvoiceViewModel(
        id: '',
        customerId: 'customer-1',
        orderId: 'order-1',
        currency: 'YER',
        commercialStatus: CommercialStatus.draft,
        accountingStatus: AccountingStatus.pending,
        subtotal: money(100),
        discountTotal: money(0),
        taxTotal: money(0),
        total: money(100),
        createdBy: 'creator-1',
        lines: [
          InvoiceLineViewModel(
            orderLineId: 'order-line-1',
            productId: 'product-1',
            quantity: money(1),
            unitPrice: money(100),
            discount: money(0),
            tax: money(0),
            netAmount: money(100),
          ),
        ],
      );
      expect(
        await invoicing.create(
          invoice: invoice,
          policy: InvoicingPolicy.delivered,
        ),
        isA<CommandSuccess<SalesInvoiceViewModel>>(),
      );
      expect(
        await invoicing.approve('invoice-1', 'creator-1'),
        isA<CommandFailure<SalesInvoiceViewModel>>(),
      );
      expect(
        await invoicing.approve('invoice-1', 'approver-1'),
        isA<CommandSuccess<SalesInvoiceViewModel>>(),
      );
      expect(backend.invoiceAccountingStatus, AccountingStatus.accepted);

      final payments = PaymentsController(
        repository: _PaymentsRepository(backend),
      );
      expect(
        await payments.record(
          PaymentViewModel(
            id: '',
            customerId: 'customer-1',
            paymentType: PaymentType.payment,
            amount: money(100),
            currency: 'YER',
            allocations: const [],
          ),
        ),
        isA<CommandSuccess<PaymentViewModel>>(),
      );
      expect(
        await payments.allocate(
          paymentId: 'payment-1',
          request: const AllocatePaymentRequest(
            invoiceId: 'invoice-1',
            amount: '100',
          ),
        ),
        isA<CommandSuccess<PaymentViewModel>>(),
      );
      expect(backend.allocatedAmount, 100);
      expect(backend.paymentStatus, PaymentStatus.paid);

      final returns = ReturnsController(
        repository: _ReturnsRepository(backend),
      );
      expect(
        await returns.request(
          SalesReturnViewModel(
            id: '',
            status: ReturnStatus.requested,
            reason: 'Damaged item',
            originalInvoiceId: 'invoice-1',
            deliveryId: 'delivery-1',
            lines: const [],
          ),
        ),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(
        await returns.approve('return-1'),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(
        await returns.inspect('return-1'),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(
        await returns.complete('return-1'),
        isA<CommandSuccess<SalesReturnViewModel>>(),
      );
      expect(backend.returnStatus, ReturnStatus.completed);

      customers.close();
      catalog.close();
      quotationLifecycle.close();
      orders.close();
      fulfillment.close();
      invoicing.close();
      payments.close();
      returns.close();
    },
  );
}
