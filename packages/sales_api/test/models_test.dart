import 'package:flutter_test/flutter_test.dart';
import 'package:sales_api/sales_api.dart';

void main() {
  group('customer payloads', () {
    test('parses the Go PascalCase profile with addresses', () {
      final profile = CustomerProfile.fromJson({
        'ID': '11111111-1111-1111-1111-111111111111',
        'TenantID': '22222222-2222-2222-2222-222222222222',
        'CompanyID': '33333333-3333-3333-3333-333333333333',
        'CustomerCode': 'C-001',
        'CustomerRef': 'ACME',
        'Name': 'Acme Trading',
        'DefaultCurrency': 'USD',
        'PaymentTermsDays': 30,
        'Status': 'Active',
        'Addresses': [
          {
            'ID': '44444444-4444-4444-4444-444444444444',
            'AddressType': 'billing',
            'Line1': '1 Market St',
            'City': 'Dubai',
            'CountryCode': 'AE',
            'PostalCode': '00000',
            'IsBillingDefault': true,
          },
        ],
        'CreatedAt': '2026-01-01T10:00:00Z',
      });

      expect(profile.customerRef, 'ACME');
      expect(profile.isActive, isTrue);
      expect(profile.paymentTermsDays, 30);
      expect(profile.addresses, hasLength(1));
      expect(profile.addresses.single.isBillingDefault, isTrue);
    });

    test('serialises create requests using PascalCase field names', () {
      final json = const CreateCustomerRequest(
        customerCode: 'C-002',
        customerRef: 'BETA',
        name: 'Beta LLC',
        defaultCurrency: 'EUR',
      ).toJson();

      expect(json['CustomerCode'], 'C-002');
      expect(json['CustomerRef'], 'BETA');
      expect(json.containsKey('customer_code'), isFalse);
    });
  });

  group('paginated responses', () {
    test('parses page metadata and items', () {
      final page = PageResult.fromJson({
        'page': 2,
        'page_size': 20,
        'total': 45,
        'items': [
          {
            'id': '11111111-1111-1111-1111-111111111111',
            'customer_id': '22222222-2222-2222-2222-222222222222',
            'currency': 'USD',
            'invoicing_policy': 'DELIVERED',
            'lines': <Map<String, dynamic>>[],
          },
        ],
      }, SalesOrder.fromJson);

      expect(page.page, 2);
      expect(page.total, 45);
      expect(page.hasMore, isTrue);
      expect(page.items.single.currency, 'USD');
    });
  });

  group('order and invoice payloads', () {
    test('parses snake_case decimals as exact strings', () {
      final order = SalesOrder.fromJson({
        'id': '11111111-1111-1111-1111-111111111111',
        'tenant_id': '22222222-2222-2222-2222-222222222222',
        'company_id': '33333333-3333-3333-3333-333333333333',
        'customer_id': '44444444-4444-4444-4444-444444444444',
        'order_number': 'SO-1',
        'currency': 'USD',
        'order_status': 'Confirmed',
        'fulfillment_status': 'Partial',
        'invoicing_status': 'Not Invoiced',
        'payment_status': 'Unpaid',
        'invoicing_policy': 'DELIVERED',
        'version': 2,
        'subtotal': 100.5,
        'discount_total': '0.50',
        'tax_total': 5,
        'total': '105.00',
        'lines': [
          {
            'product_id': '55555555-5555-5555-5555-555555555555',
            'ordered_quantity': 2,
            'delivered_quantity': 1,
            'invoiced_quantity': 0,
            'unit_price': '50.25',
          },
        ],
        'snapshot_locked': true,
      });

      expect(order.orderStatus, OrderStatus.confirmed);
      expect(order.subtotal, '100.5');
      expect(order.total, '105.00');
      expect(order.lines.single.orderedQuantity, '2');
      expect(order.snapshotLocked, isTrue);
    });

    test('parses invoice and pricing breakdown', () {
      final invoice = SalesInvoice.fromJson({
        'id': '11111111-1111-1111-1111-111111111111',
        'currency': 'USD',
        'commercial_status': 'COMMERCIAL_POSTED',
        'accounting_status': 'ACCEPTED',
        'total': '30000.00',
        'lines': [
          {
            'order_line_id': '22222222-2222-2222-2222-222222222222',
            'product_id': '33333333-3333-3333-3333-333333333333',
            'quantity': '1',
            'unit_price': '30000.00',
            'net_amount': '30000.00',
          },
        ],
      });

      expect(invoice.commercialStatus, CommercialStatus.commercialPosted);
      expect(invoice.accountingStatus, AccountingStatus.accepted);
      expect(invoice.lines.single.netAmount, '30000.00');

      final breakdown = PricingBreakdown.fromJson({
        'Currency': 'USD',
        'Subtotal': '30.02',
        'LineDiscountTotal': '3.00',
        'DocumentDiscountTotal': '1.35',
        'TaxTotal': '4.00',
        'Total': '29.67',
        'Lines': [
          {
            'ProductID': 'A',
            'Quantity': '3',
            'UnitPrice': '10.005',
            'LineDiscount': '3.00',
            'Tax': '4.00',
            'Net': '25.67',
            'Total': '29.67',
          },
        ],
        'RequiresDiscountApproval': false,
      });

      expect(breakdown.subtotal, '30.02');
      expect(breakdown.lines.single.productId, 'A');
      expect(breakdown.requiresDiscountApproval, isFalse);
    });
  });

  group('returns and reports', () {
    test('parses return lifecycle payloads', () {
      final salesReturn = SalesReturn.fromJson({
        'id': '11111111-1111-1111-1111-111111111111',
        'original_invoice_id': '22222222-2222-2222-2222-222222222222',
        'return_number': 'RT-1',
        'status': 'Inspected',
        'reason': 'damaged',
        'lines': [
          {
            'invoice_line_id': '33333333-3333-3333-3333-333333333333',
            'quantity': 1,
          },
        ],
      });

      expect(salesReturn.status, ReturnStatus.inspected);
      expect(salesReturn.lines.single.quantity, '1');
    });

    test('parses reporting payloads', () {
      final summary = SalesSummary.fromJson({
        'tenant_id': '11111111-1111-1111-1111-111111111111',
        'company_id': '22222222-2222-2222-2222-222222222222',
        'amount': '1234.50',
        'quantity': '10',
        'operational': true,
        'from_date': '2026-01-01',
        'to_date': '2026-01-31',
      });

      expect(summary.amount, '1234.50');
      expect(summary.operational, isTrue);
    });
  });

  test('exposes every documented route', () {
    expect(SalesApiPaths.customers, '/api/v1/customers');
    expect(SalesApiPaths.orderDeliveries('o1'), '/api/v1/orders/o1/deliveries');
    expect(SalesApiPaths.allocatePayment('p1'), '/api/v1/payments/p1/allocate');
    expect(SalesApiPaths.commercialAging, '/api/v1/reports/commercial-aging');
    expect(SalesApiPaths.health, '/healthz');
  });
}
