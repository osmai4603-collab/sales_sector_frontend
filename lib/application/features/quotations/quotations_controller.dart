import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class QuotationsController
    extends BaseController<PagedState<QuotationViewModel>> {
  QuotationsController({
    QuotationsRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<QuotationsRepository>(),
       super(
         const PagedInitial(),
         globalErrorController: globalErrorController,
       );

  final QuotationsRepository _repository;
  AsyncViewState<QuotationViewModel> detailState =
      const AsyncInitial<QuotationViewModel>();
  CommandState<QuotationViewModel> commandState =
      const CommandIdle<QuotationViewModel>();
  int _pageSize = 20;
  String? _query;
  String? _status;
  String? _customerId;

  Future<void> load({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
  }) async {
    _pageSize = pageSize;
    _query = query;
    _status = status;
    _customerId = customerId;
    emit(PagedLoadingFirstPage<QuotationViewModel>());
    final result = await _repository.list(
      page: page,
      pageSize: pageSize,
      query: query,
      status: status,
      customerId: customerId,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.items.map(QuotationsMapper.fromApi).toList();
      emit(
        items.isEmpty
            ? PagedEmpty<QuotationViewModel>()
            : PagedSuccess<QuotationViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(PagedFailure<QuotationViewModel>(result.error));
    }
  }

  Future<void> refresh() => load(
    page: 1,
    pageSize: _pageSize,
    query: _query,
    status: _status,
    customerId: _customerId,
  );
  Future<void> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
    String? customerId,
  }) => load(
    page: page,
    pageSize: pageSize,
    query: query,
    status: status,
    customerId: customerId,
  );

  Future<void> loadNextPage() async {
    final current = switch (state) {
      PagedSuccess<QuotationViewModel> value => value,
      PagedFailure<QuotationViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null ||
        current.page * current.pageSize >= current.total) {
      return;
    }

    emit(
      PagedLoadingNextPage<QuotationViewModel>(
        items: current.items,
        page: current.page,
        pageSize: current.pageSize,
        total: current.total,
      ),
    );
    final result = await _repository.list(
      page: current.page + 1,
      pageSize: current.pageSize,
      query: _query,
      status: _status,
      customerId: _customerId,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      emit(
        PagedSuccess<QuotationViewModel>(
          items: result.data.items.map(QuotationsMapper.fromApi).toList(),
          page: result.data.page,
          pageSize: result.data.pageSize,
          total: result.data.total,
        ),
      );
    } else {
      emit(PagedFailure<QuotationViewModel>(result.error, previousData: current));
    }
  }

  Future<void> loadPreviousPage() async {
    final current = switch (state) {
      PagedSuccess<QuotationViewModel> value => value,
      PagedFailure<QuotationViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.page <= 1) return;
    await load(
      page: current.page - 1,
      pageSize: current.pageSize,
      query: _query,
      status: _status,
      customerId: _customerId,
    );
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<QuotationViewModel>();
    final result = await _repository.get(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(QuotationsMapper.fromApi(result.data))
        : AsyncFailure<QuotationViewModel>(result.error);
  }

  Future<CommandState<QuotationViewModel>> create(
    CreateQuotationInput input,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.create(
          QuotationsMapper.toRequest(input),
        );
        return response.isSuccess
            ? ApiSuccess<QuotationViewModel>(
                QuotationsMapper.fromApi(response.data),
              )
            : ApiFailure<QuotationViewModel>(response.error);
      },
      key: 'quotations.create',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<QuotationViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<QuotationViewModel>> confirm(String id) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.confirm(id);
        return response.isSuccess
            ? ApiSuccess<QuotationViewModel>(
                QuotationsMapper.fromApi(response.data),
              )
            : ApiFailure<QuotationViewModel>(response.error);
      },
      key: 'quotations.confirm.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<QuotationViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<QuotationViewModel>> update(
    String id,
    CreateQuotationInput input,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.update(
          id,
          QuotationsMapper.toRequest(input),
        );
        return response.isSuccess
            ? ApiSuccess<QuotationViewModel>(
                QuotationsMapper.fromApi(response.data),
              )
            : ApiFailure<QuotationViewModel>(response.error);
      },
      key: 'quotations.update.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<QuotationViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<QuotationViewModel>> send(String id) =>
      _transition(id, 'send', _repository.send);

  Future<CommandState<QuotationViewModel>> reject(String id) =>
      _transition(id, 'reject', _repository.reject);

  Future<CommandState<QuotationViewModel>> cancel(String id) =>
      _transition(id, 'cancel', _repository.cancel);

  Future<CommandState<QuotationViewModel>> convert(String id) =>
      _transition(id, 'convert', _repository.convert);

  Future<CommandState<QuotationViewModel>> _transition(
    String id,
    String action,
    Future<ApiResult<Quotation>> Function(String id, {RequestContext? context})
    operation,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await operation(id);
        return response.isSuccess
            ? ApiSuccess<QuotationViewModel>(
                QuotationsMapper.fromApi(response.data),
              )
            : ApiFailure<QuotationViewModel>(response.error);
      },
      key: 'quotations.$action.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<QuotationViewModel>) await refresh();
    return result ?? commandState;
  }
}
