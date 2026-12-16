import 'package:sales_api/sales_api.dart';

abstract interface class InvoicingRepository {
  Future<ApiResult<PageResult<SalesInvoice>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  });
  Future<ApiResult<SalesInvoice>> get(String id, {RequestContext? context});
  Future<ApiResult<SalesInvoice>> create(
    CreateInvoiceRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<SalesInvoice>> approve(
    String id,
    ApproveInvoiceRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<CreditNote>> issueCreditNote(
    CreateCreditNoteRequest request, {
    RequestContext? context,
  });
  Future<ApiResult<DebitNote>> issueDebitNote(
    DebitNote request, {
    RequestContext? context,
  });
}

class InvoicingRepositoryImpl implements InvoicingRepository {
  const InvoicingRepositoryImpl(this._api);
  final InvoicingApi _api;

  @override
  Future<ApiResult<PageResult<SalesInvoice>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) => _api.list(
    page: page,
    pageSize: pageSize,
    status: status,
    context: context,
  );
  @override
  Future<ApiResult<SalesInvoice>> get(String id, {RequestContext? context}) =>
      _api.get(id, context: context);
  @override
  Future<ApiResult<SalesInvoice>> create(
    CreateInvoiceRequest request, {
    RequestContext? context,
  }) => _api.create(request, context: context);
  @override
  Future<ApiResult<SalesInvoice>> approve(
    String id,
    ApproveInvoiceRequest request, {
    RequestContext? context,
  }) => _api.approve(id, request, context: context);
  @override
  Future<ApiResult<CreditNote>> issueCreditNote(
    CreateCreditNoteRequest request, {
    RequestContext? context,
  }) => _api.issueCreditNote(request, context: context);
  @override
  Future<ApiResult<DebitNote>> issueDebitNote(
    DebitNote request, {
    RequestContext? context,
  }) => _api.issueDebitNote(request, context: context);
}
