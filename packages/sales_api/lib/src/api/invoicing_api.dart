import '../models/models.dart';
import '../network/network_api.dart';
import '../network/network_result.dart';
import 'api_paths.dart';

/// Invoicing module: invoices, credit notes and debit notes.
class InvoicingApi {
  const InvoicingApi(this._api);

  final NetworkAPI _api;

  Future<ApiResult<PageResult<SalesInvoice>>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    RequestContext? context,
  }) {
    return _api.get<PageResult<SalesInvoice>>(
      endpoint: SalesApiPaths.invoices,
      queryParameters: pageQuery(
        page: page,
        pageSize: pageSize,
        status: status,
      ),
      headers: context?.headers,
      fromJson: (json) => PageResult.fromJson(json, SalesInvoice.fromJson),
    );
  }

  Future<ApiResult<SalesInvoice>> get(String id, {RequestContext? context}) {
    return _api.get<SalesInvoice>(
      endpoint: SalesApiPaths.invoice(id),
      headers: context?.headers,
      fromJson: SalesInvoice.fromJson,
    );
  }

  Future<ApiResult<SalesInvoice>> create(
    CreateInvoiceRequest request, {
    RequestContext? context,
  }) {
    return _api.post<SalesInvoice>(
      endpoint: SalesApiPaths.invoices,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: SalesInvoice.fromJson,
    );
  }

  Future<ApiResult<SalesInvoice>> approve(
    String id,
    ApproveInvoiceRequest request, {
    RequestContext? context,
  }) {
    return _api.post<SalesInvoice>(
      endpoint: SalesApiPaths.approveInvoice(id),
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: SalesInvoice.fromJson,
    );
  }

  Future<ApiResult<CreditNote>> issueCreditNote(
    CreateCreditNoteRequest request, {
    RequestContext? context,
  }) {
    return _api.post<CreditNote>(
      endpoint: SalesApiPaths.creditNotes,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: CreditNote.fromJson,
    );
  }

  Future<ApiResult<DebitNote>> issueDebitNote(
    DebitNote request, {
    RequestContext? context,
  }) {
    return _api.post<DebitNote>(
      endpoint: SalesApiPaths.debitNotes,
      data: request.toJson(),
      headers: commandHeaders(context),
      fromJson: DebitNote.fromJson,
    );
  }
}
