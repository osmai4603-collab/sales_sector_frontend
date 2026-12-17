/// Canonical route table for the sales backend.
///
/// The configured base URL is the server origin (for example
/// `http://127.0.0.1:8080`); every business route lives under `/api/v1`.
/// Liveness and metrics endpoints are registered at the origin root.
abstract final class SalesApiPaths {
  static const v1 = '/api/v1';

  static const authLogin = '$v1/auth/login';
  static const authLogout = '$v1/auth/logout';
  static const authRefresh = '$v1/auth/refresh';

  static const customers = '$v1/customers';
  static String customer(String id) => '$customers/$id';
  static String customerStatus(String id) => '${customer(id)}/status';

  static const products = '$v1/products';
  static String product(String id) => '$products/$id';
  static const uoms = '$v1/uoms';

  static const pricingQuotes = '$v1/pricing/quotes';

  static const quotations = '$v1/quotations';
  static String quotation(String id) => '$quotations/$id';
  static String confirmQuotation(String id) => '${quotation(id)}/confirm';
  static String sendQuotation(String id) => '${quotation(id)}/send';
  static String cancelQuotation(String id) => '${quotation(id)}/cancel';
  static String rejectQuotation(String id) => '${quotation(id)}/reject';
  static String convertQuotation(String id) => '${quotation(id)}/convert';

  static const orders = '$v1/orders';
  static String order(String id) => '$orders/$id';
  static String confirmOrder(String id) => '${order(id)}/confirm';
  static String approveOrder(String id) => '${order(id)}/approve';
  static String cancelOrder(String id) => '${order(id)}/cancel';
  static String orderDeliveries(String id) => '${order(id)}/deliveries';

  static const deliveries = '$v1/deliveries';
  static String delivery(String id) => '$deliveries/$id';

  static const invoices = '$v1/invoices';
  static String invoice(String id) => '$invoices/$id';
  static String approveInvoice(String id) => '${invoice(id)}/approve';
  static const creditNotes = '$v1/credit-notes';
  static const debitNotes = '$v1/debit-notes';

  static const payments = '$v1/payments';
  static String payment(String id) => '$payments/$id';
  static String allocatePayment(String id) => '${payment(id)}/allocate';
  static const advances = '$v1/advances';
  static const refunds = '$v1/refunds';

  static const returns = '$v1/returns';
  static String salesReturn(String id) => '$returns/$id';
  static String approveReturn(String id) => '${salesReturn(id)}/approve';
  static String inspectReturn(String id) => '${salesReturn(id)}/inspect';
  static String completeReturn(String id) => '${salesReturn(id)}/complete';
  static String rejectReturn(String id) => '${salesReturn(id)}/reject';

  static const salesSummary = '$v1/reports/sales-summary';
  static const fulfillmentBacklog = '$v1/reports/fulfillment-backlog';
  static const commercialAging = '$v1/reports/commercial-aging';

  static const health = '/healthz';
  static const readiness = '/readyz';
  static const metrics = '/metrics';
}
