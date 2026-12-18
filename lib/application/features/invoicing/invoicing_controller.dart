import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class InvoicingController
    extends BaseController<PagedState<SalesInvoiceViewModel>> {
  InvoicingController({
    InvoicingRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<InvoicingRepository>(),
       super(
         const PagedInitial(),
         globalErrorController: globalErrorController,
       );

  final InvoicingRepository _repository;
  AsyncViewState<SalesInvoiceViewModel> detailState =
      const AsyncInitial<SalesInvoiceViewModel>();
  CommandState<SalesInvoiceViewModel> commandState =
      const CommandIdle<SalesInvoiceViewModel>();
  int _pageSize = 20;
  String? _status;

  Future<void> load({int page = 1, int pageSize = 20, String? status}) async {
    _pageSize = pageSize;
    _status = status;
    emit(PagedLoadingFirstPage<SalesInvoiceViewModel>());
    final result = await _repository.list(
      page: page,
      pageSize: pageSize,
      status: status,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.items.map(InvoicingMapper.fromApi).toList();
      emit(
        items.isEmpty
            ? PagedEmpty<SalesInvoiceViewModel>()
            : PagedSuccess<SalesInvoiceViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(PagedFailure<SalesInvoiceViewModel>(result.error));
    }
  }

  Future<void> refresh() => load(page: 1, pageSize: _pageSize, status: _status);
  Future<void> list({int page = 1, int pageSize = 20, String? status}) =>
      load(page: page, pageSize: pageSize, status: status);

  Future<void> loadNextPage() async {
    final current = switch (state) {
      PagedSuccess<SalesInvoiceViewModel> value => value,
      PagedFailure<SalesInvoiceViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.items.length >= current.total) return;
    emit(
      PagedLoadingNextPage<SalesInvoiceViewModel>(
        items: current.items,
        page: current.page,
        pageSize: current.pageSize,
        total: current.total,
      ),
    );
    final result = await _repository.list(
      page: current.page + 1,
      pageSize: current.pageSize,
      status: _status,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      emit(
        PagedSuccess<SalesInvoiceViewModel>(
          items: result.data.items.map(InvoicingMapper.fromApi).toList(),
          page: result.data.page,
          pageSize: result.data.pageSize,
          total: result.data.total,
        ),
      );
    } else {
      emit(PagedFailure<SalesInvoiceViewModel>(result.error, previousData: current));
    }
  }

  Future<void> loadPreviousPage() async {
    final current = switch (state) {
      PagedSuccess<SalesInvoiceViewModel> value => value,
      PagedFailure<SalesInvoiceViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.page <= 1) return;
    await load(page: current.page - 1, pageSize: current.pageSize, status: _status);
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<SalesInvoiceViewModel>();
    final result = await _repository.get(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(InvoicingMapper.fromApi(result.data))
        : AsyncFailure<SalesInvoiceViewModel>(result.error);
  }

  Future<CommandState<SalesInvoiceViewModel>> create({
    required SalesInvoiceViewModel invoice,
    required String policy,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.create(
          InvoicingMapper.toRequest(invoice: invoice, policy: policy),
        );
        return response.isSuccess
            ? ApiSuccess<SalesInvoiceViewModel>(
                InvoicingMapper.fromApi(response.data),
              )
            : ApiFailure<SalesInvoiceViewModel>(response.error);
      },
      key: 'invoices.create',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SalesInvoiceViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<SalesInvoiceViewModel>> approve(
    String id,
    String approverId,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.approve(
          id,
          ApproveInvoiceRequest(approverId),
        );
        return response.isSuccess
            ? ApiSuccess<SalesInvoiceViewModel>(
                InvoicingMapper.fromApi(response.data),
              )
            : ApiFailure<SalesInvoiceViewModel>(response.error);
      },
      key: 'invoices.approve.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SalesInvoiceViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<CreditNote>> issueCreditNote(
    CreateCreditNoteRequest request,
  ) async {
    return (await runCommandState(
          () => _repository.issueCreditNote(request),
          key: 'invoices.creditNote',
        )) ??
        const CommandIdle<CreditNote>();
  }

  Future<CommandState<DebitNote>> issueDebitNote(DebitNote request) async {
    return (await runCommandState(
          () => _repository.issueDebitNote(request),
          key: 'invoices.debitNote',
        )) ??
        const CommandIdle<DebitNote>();
  }
}
