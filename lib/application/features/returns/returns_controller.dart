import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class ReturnsController
    extends BaseController<PagedState<SalesReturnViewModel>> {
  ReturnsController({
    ReturnsRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<ReturnsRepository>(),
       super(
         const PagedInitial(),
         globalErrorController: globalErrorController,
       );

  final ReturnsRepository _repository;
  AsyncViewState<SalesReturnViewModel> detailState =
      const AsyncInitial<SalesReturnViewModel>();
  CommandState<SalesReturnViewModel> commandState =
      const CommandIdle<SalesReturnViewModel>();
  int _pageSize = 20;
  String? _status;

  Future<void> load({int page = 1, int pageSize = 20, String? status}) async {
    _pageSize = pageSize;
    _status = status;
    emit(PagedLoadingFirstPage<SalesReturnViewModel>());
    final result = await _repository.list(
      page: page,
      pageSize: pageSize,
      status: status,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.items.map(ReturnsMapper.fromApi).toList();
      emit(
        items.isEmpty
            ? PagedEmpty<SalesReturnViewModel>()
            : PagedSuccess<SalesReturnViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(PagedFailure<SalesReturnViewModel>(result.error));
    }
  }

  Future<void> refresh() => load(page: 1, pageSize: _pageSize, status: _status);
  Future<void> list({int page = 1, int pageSize = 20, String? status}) =>
      load(page: page, pageSize: pageSize, status: status);

  Future<void> loadNextPage() async {
    final current = switch (state) {
      PagedSuccess<SalesReturnViewModel> value => value,
      PagedFailure<SalesReturnViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.items.length >= current.total) return;
    emit(
      PagedLoadingNextPage<SalesReturnViewModel>(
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
        PagedSuccess<SalesReturnViewModel>(
          items: result.data.items.map(ReturnsMapper.fromApi).toList(),
          page: result.data.page,
          pageSize: result.data.pageSize,
          total: result.data.total,
        ),
      );
    } else {
      emit(PagedFailure<SalesReturnViewModel>(result.error, previousData: current));
    }
  }

  Future<void> loadPreviousPage() async {
    final current = switch (state) {
      PagedSuccess<SalesReturnViewModel> value => value,
      PagedFailure<SalesReturnViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.page <= 1) return;
    await load(page: current.page - 1, pageSize: current.pageSize, status: _status);
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<SalesReturnViewModel>();
    final result = await _repository.get(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(ReturnsMapper.fromApi(result.data))
        : AsyncFailure<SalesReturnViewModel>(result.error);
  }

  Future<CommandState<SalesReturnViewModel>> request(
    SalesReturnViewModel input, {
    RequestContext? context,
  }) => _transition(
    'returns.request',
    () => _repository.request(ReturnsMapper.toRequest(input), context: context),
  );

  Future<CommandState<SalesReturnViewModel>> approve(
    String id, {
    RequestContext? context,
  }) => _transition(
    'returns.approve.$id',
    () => _repository.approve(id, context: context),
  );
  Future<CommandState<SalesReturnViewModel>> inspect(
    String id, {
    RequestContext? context,
  }) => _transition(
    'returns.inspect.$id',
    () => _repository.inspect(id, context: context),
  );
  Future<CommandState<SalesReturnViewModel>> complete(
    String id, {
    RequestContext? context,
  }) => _transition(
    'returns.complete.$id',
    () => _repository.complete(id, context: context),
  );
  Future<CommandState<SalesReturnViewModel>> reject(
    String id, {
    RequestContext? context,
  }) => _transition(
    'returns.reject.$id',
    () => _repository.reject(id, context: context),
  );

  Future<CommandState<SalesReturnViewModel>> _transition(
    String key,
    Future<ApiResult<SalesReturn>> Function() action,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await action();
        return response.isSuccess
            ? ApiSuccess<SalesReturnViewModel>(
                ReturnsMapper.fromApi(response.data),
              )
            : ApiFailure<SalesReturnViewModel>(response.error);
      },
      key: key,
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SalesReturnViewModel>) {
      detailState = AsyncSuccess(result.result);
      await refresh();
    }
    return result ?? commandState;
  }
}
