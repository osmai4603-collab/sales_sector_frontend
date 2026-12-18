import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class PaymentsController extends BaseController<PagedState<PaymentViewModel>> {
  PaymentsController({
    PaymentsRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<PaymentsRepository>(),
       super(
         const PagedInitial(),
         globalErrorController: globalErrorController,
       );

  final PaymentsRepository _repository;
  AsyncViewState<PaymentViewModel> detailState =
      const AsyncInitial<PaymentViewModel>();
  CommandState<PaymentViewModel> commandState =
      const CommandIdle<PaymentViewModel>();
  int _pageSize = 20;
  String? _status;

  Future<void> load({int page = 1, int pageSize = 20, String? status}) async {
    _pageSize = pageSize;
    _status = status;
    emit(PagedLoadingFirstPage<PaymentViewModel>());
    final result = await _repository.list(
      page: page,
      pageSize: pageSize,
      status: status,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.items.map(PaymentsMapper.fromApi).toList();
      emit(
        items.isEmpty
            ? PagedEmpty<PaymentViewModel>()
            : PagedSuccess<PaymentViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(PagedFailure<PaymentViewModel>(result.error));
    }
  }

  Future<void> refresh() => load(page: 1, pageSize: _pageSize, status: _status);
  Future<void> list({int page = 1, int pageSize = 20, String? status}) =>
      load(page: page, pageSize: pageSize, status: status);

  Future<void> loadNextPage() async {
    final current = switch (state) {
      PagedSuccess<PaymentViewModel> value => value,
      PagedFailure<PaymentViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.items.length >= current.total) return;
    emit(
      PagedLoadingNextPage<PaymentViewModel>(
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
        PagedSuccess<PaymentViewModel>(
          items: result.data.items.map(PaymentsMapper.fromApi).toList(),
          page: result.data.page,
          pageSize: result.data.pageSize,
          total: result.data.total,
        ),
      );
    } else {
      emit(PagedFailure<PaymentViewModel>(result.error, previousData: current));
    }
  }

  Future<void> loadPreviousPage() async {
    final current = switch (state) {
      PagedSuccess<PaymentViewModel> value => value,
      PagedFailure<PaymentViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.page <= 1) return;
    await load(page: current.page - 1, pageSize: current.pageSize, status: _status);
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<PaymentViewModel>();
    final result = await _repository.get(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(PaymentsMapper.fromApi(result.data))
        : AsyncFailure<PaymentViewModel>(result.error);
  }

  Future<CommandState<PaymentViewModel>> record(
    PaymentViewModel input, {
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.record(
          PaymentsMapper.toRequest(input),
          context: context,
        );
        return response.isSuccess
            ? ApiSuccess<PaymentViewModel>(
                PaymentsMapper.fromApi(response.data),
              )
            : ApiFailure<PaymentViewModel>(response.error);
      },
      key: 'payments.record',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<PaymentViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<PaymentViewModel>> allocate({
    required String paymentId,
    required AllocatePaymentRequest request,
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.allocate(
          paymentId,
          request,
          context: context,
        );
        return response.isSuccess
            ? ApiSuccess<PaymentViewModel>(
                PaymentsMapper.fromApi(response.data),
              )
            : ApiFailure<PaymentViewModel>(response.error);
      },
      key: 'payments.allocate.$paymentId',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<PaymentViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<PaymentViewModel>> recordAdvance(
    PaymentViewModel input, {
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.recordAdvance(
          PaymentsMapper.toRequest(input),
          context: context,
        );
        return response.isSuccess
            ? ApiSuccess<PaymentViewModel>(
                PaymentsMapper.fromApi(response.data),
              )
            : ApiFailure<PaymentViewModel>(response.error);
      },
      key: 'payments.advance',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<PaymentViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<Refund>> recordRefund(
    RefundViewModel input, {
    RequestContext? context,
  }) async {
    return (await runCommandState(
          () => _repository.recordRefund(
            PaymentsMapper.toRefundRequest(input),
            context: context,
          ),
          key: 'payments.refund',
        )) ??
        const CommandIdle<Refund>();
  }
}
