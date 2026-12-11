# sales_api

Typed Dart client for the Sales Backend REST contract
(`sales_backend/docs/openapi/v1/openapi.yaml`).

The package contains no widgets: it defines the request/response models, the
`NetworkAPI` transport contract, and one API class per backend module.

## Modules

| Class | Routes |
| --- | --- |
| `CustomersApi` | `/api/v1/customers`, `/{id}`, `/{id}/status` |
| `CatalogApi` | `/api/v1/products`, `/api/v1/uoms` |
| `PricingApi` | `/api/v1/pricing/quotes` |
| `QuotationsApi` | `/api/v1/quotations`, `/{id}`, `/{id}/confirm` |
| `OrdersApi` | `/api/v1/orders`, `/{id}`, `confirm`, `approve`, `cancel` |
| `FulfillmentApi` | `/api/v1/deliveries`, `/api/v1/orders/{id}/deliveries` |
| `InvoicingApi` | `/api/v1/invoices`, `credit-notes`, `debit-notes` |
| `PaymentsApi` | `/api/v1/payments`, `advances`, `refunds`, `/{id}/allocate` |
| `ReturnsApi` | `/api/v1/returns`, `approve`, `inspect`, `complete`, `reject` |
| `ReportsApi` | `/api/v1/reports/sales-summary`, `fulfillment-backlog`, `commercial-aging` |
| `ObservabilityApi` | `/healthz`, `/readyz`, `/metrics` |

All methods return `ApiResult<T>` (`ApiSuccess<T>` or `ApiFailure<T>` with an
`ApiError`), so callers never handle `DioException` directly.

## Usage

```dart
import 'package:sales_api/sales_api.dart';

final result = await client.customers.list(page: 1, pageSize: 20);

switch (result) {
  case ApiSuccess(:final data):
    for (final customer in data.items) {
      print('${customer.customerRef} — ${customer.name}');
    }
  case ApiFailure(:final error):
    print('request failed: $error');
}
```

Command endpoints accept an optional `RequestContext` carrying the
`X-Tenant-ID`, `X-Company-ID`, `X-Correlation-ID` and `Idempotency-Key`
headers. When no key is supplied a unique one is generated per call:

```dart
await client.orders.create(
  SalesOrder(
    customerId: customerId,
    currency: 'USD',
    invoicingPolicy: InvoicingPolicy.delivered,
    lines: [OrderLine(productId: productId, orderedQuantity: '2', unitPrice: '10.00')],
  ),
  context: const RequestContext(idempotencyKey: 'order-2026-0001'),
);
```

## Payload conventions

- Exact monetary and quantity values are `String` fields, matching the
  backend `Decimal` contract (no floating point loss).
- Models read both `snake_case` and Go `PascalCase` keys; request payloads use
  the exact casing each backend module expects.
- Status values are exposed as constants (`OrderStatus`, `CommercialStatus`,
  `AccountingStatus`, `ReturnStatus`, …) instead of throwing on unknown enum
  members.

## Tests

```bash
flutter test
```
