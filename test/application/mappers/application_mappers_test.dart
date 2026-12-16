import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';
import 'package:sales_sector_frontend/application/mappers/mappers.dart';
import 'package:sales_sector_frontend/application/models/models.dart';
import 'package:sales_sector_frontend/core/utils/decimal_money.dart';

void main() {
  test('customer API maps safely to view model and request', () {
    final api = CustomerProfile(
      id: 'c1',
      tenantId: 't1',
      companyId: 'co1',
      customerCode: 'C-001',
      customerRef: 'REF-1',
      name: 'Customer',
      defaultCurrency: 'YER',
      paymentTermsDays: 30,
      status: CustomerStatus.active,
    );
    final view = CustomersMapper.fromApi(api);
    expect(view.name, 'Customer');
    expect(view.customerCode, 'C-001');

    final request = CustomersMapper.toRequest(
      CreateCustomerInput(
        customerCode: 'C-002',
        customerRef: 'REF-2',
        name: 'New',
        defaultCurrency: 'YER',
        paymentTermsDays: 15,
      ),
    );
    expect(request.paymentTermsDays, 15);
  });

  test('catalog API maps product fields and request', () {
    final api = SellableItem(
      id: 'p1',
      tenantId: 't1',
      companyId: 'co1',
      sku: 'SKU-1',
      itemRef: 'REF-1',
      name: 'Product',
      itemType: ItemType.goods,
      baseUomId: 'u1',
      taxCode: 'VAT',
      isSellable: true,
    );
    expect(CatalogMapper.fromApi(api).sku, 'SKU-1');
    expect(
      CatalogMapper.toRequest(
        const CreateProductInput(
          sku: 'SKU-2',
          itemRef: 'REF-2',
          name: 'New',
          itemType: 'GOODS',
          baseUomId: 'u1',
        ),
      ).sku,
      'SKU-2',
    );
  });

  test('pricing preserves exact decimal values', () {
    final api = PricingBreakdown(
      currency: 'YER',
      subtotal: '1234567890.123456',
      lineDiscountTotal: '0.000001',
      documentDiscountTotal: '12.340000',
      taxTotal: '12345.678900',
      total: '1247035.802355',
      lines: const [],
      requiresDiscountApproval: true,
    );
    final view = PricingMapper.fromApi(api);
    expect(view.subtotal.toPlainString(), '1234567890.123456');
    expect(view.lineDiscountTotal.toPlainString(), '0.000001');

    final request = PricingMapper.toRequest(
      PricingRequestViewModel(
        currency: 'YER',
        lines: [
          PricingLineInputViewModel(
            productId: 'p1',
            quantity: DecimalMoney.parse('2.500000', places: 6),
            unitPrice: DecimalMoney.parse('123.456789', places: 6),
            lineDiscountPct: DecimalMoney.parse('7.5', places: 6),
            taxRate: DecimalMoney.parse('5.25', places: 6),
          ),
        ],
        documentDiscountPct: DecimalMoney.parse('1.25', places: 6),
        maxRoleDiscountPct: DecimalMoney.parse('10', places: 6),
      ),
    );
    expect(request.lines.single.quantity, '2.500000');
    expect(request.lines.single.unitPrice, '123.456789');
  });

  test('quotation maps dates and decimal totals exactly', () {
    final api = Quotation(
      id: 'q1',
      tenantId: 't1',
      companyId: 'co1',
      customerId: 'c1',
      quotationNumber: 'QT-1',
      status: QuotationStatus.draft,
      issueDate: DateTime.utc(2026, 1, 2),
      validUntil: DateTime.utc(2026, 2, 2),
      currency: 'YER',
      subtotal: '100.125000',
      discountTotal: '10.125000',
      taxTotal: '9.000000',
      total: '99.000000',
    );
    final view = QuotationsMapper.fromApi(api);
    expect(view.subtotal.toPlainString(), '100.125000');
    expect(view.issueDate, DateTime.utc(2026, 1, 2));
  });

  test('order preserves version and line decimal values', () {
    final api = SalesOrder(
      id: 'o1',
      customerId: 'c1',
      currency: 'YER',
      invoicingPolicy: InvoicingPolicy.delivered,
      version: 7,
      subtotal: '900.123456',
      taxTotal: '45.012345',
      total: '945.135801',
      lines: [
        const OrderLine(
          productId: 'p1',
          orderedQuantity: '2.125000',
          unitPrice: '423.587744',
        ),
      ],
      snapshotLocked: true,
    );
    final view = OrdersMapper.fromApi(api);
    expect(view.version, 7);
    expect(view.snapshotLocked, isTrue);
    expect(view.lines.single.orderedQuantity.toPlainString(), '2.125000');
    expect(view.lines.single.unitPrice.toPlainString(), '423.587744');
  });

  test('fulfillment converts delivery quantities exactly', () {
    final api = Delivery(
      id: 'd1',
      orderId: 'o1',
      lines: [const DeliveryLine(orderLineId: 'ol1', quantity: '1.234567')],
    );
    final view = FulfillmentMapper.fromApi(api);
    expect(view.lines.single.quantity.toPlainString(), '1.234567');

    final request = FulfillmentMapper.toRequest(view);
    expect(request.delivery.lines.single.quantity, '1.234567');
  });

  test('invoicing maps totals and line amounts exactly', () {
    final api = SalesInvoice(
      id: 'i1',
      customerId: 'c1',
      orderId: 'o1',
      currency: 'YER',
      subtotal: '100.000001',
      discountTotal: '1.000001',
      taxTotal: '9.900000',
      total: '108.899999',
      lines: [
        const InvoiceLine(
          orderLineId: 'ol1',
          productId: 'p1',
          quantity: '3.000001',
          unitPrice: '33.333333',
        ),
      ],
    );
    final view = InvoicingMapper.fromApi(api);
    expect(view.total.toPlainString(), '108.899999');
    expect(view.lines.single.quantity.toPlainString(), '3.000001');
  });

  test('payments preserves allocated amounts and refunds', () {
    final api = Payment(
      id: 'pay1',
      customerId: 'c1',
      amount: '1000.123456',
      currency: 'YER',
      allocations: [
        const PaymentAllocation(invoiceId: 'i1', allocatedAmount: '250.123456'),
      ],
    );
    final view = PaymentsMapper.fromApi(api);
    expect(view.amount.toPlainString(), '1000.123456');
    expect(
      view.allocations.single.allocatedAmount.toPlainString(),
      '250.123456',
    );
  });

  test('returns preserve quantities and localized identifiers', () {
    final api = SalesReturn(
      id: 'r1',
      originalInvoiceId: 'i1',
      returnNumber: 'RT-1',
      reason: 'Damaged',
      lines: [
        const ReturnLine(
          invoiceLineId: 'il1',
          quantity: '1.125000',
          unitPrice: '10.555555',
          netAmount: '11.874999',
        ),
      ],
    );
    final view = ReturnsMapper.fromApi(api);
    expect(view.lines.single.quantity.toPlainString(), '1.125000');
    expect(view.lines.single.netAmount.toPlainString(), '11.874999');
  });

  test('reports preserve decimal summary and aging amounts', () {
    final summary = SalesSummary(
      tenantId: 't1',
      companyId: 'co1',
      amount: '9876543.210987',
      quantity: '123.456789',
      operational: true,
      fromDate: '2026-01-01',
      toDate: '2026-01-31',
    );
    final aging = CommercialAging(
      tenantId: 't1',
      companyId: 'co1',
      invoiceId: 'i1',
      openAmount: '55.123456',
      asOf: '2026-01-31',
      ageDays: 45,
      operational: true,
      source: 'ledger',
    );
    expect(
      ReportsMapper.salesSummaryFromApi(summary).amount.toPlainString(),
      '9876543.210987',
    );
    expect(
      ReportsMapper.commercialAgingFromApi(aging).openAmount.toPlainString(),
      '55.123456',
    );
  });
}
