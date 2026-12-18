import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class OrdersController extends BaseController<PagedState<SalesOrderViewModel>> {
  OrdersController({
    OrdersRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<OrdersRepository>(),
       super(
         const PagedInitial(),
         globalErrorController: globalErrorController,
       );

  final OrdersRepository _repository;
  AsyncViewState<SalesOrderViewModel> detailState =
      const AsyncInitial<SalesOrderViewModel>();
  CommandState<SalesOrderViewModel> commandState =
      const CommandIdle<SalesOrderViewModel>();
  int _pageSize = 20;
  String? _status;

  Future<void> load({int page = 1, int pageSize = 20, String? status}) async {
    _pageSize = pageSize;
    _status = status;
    emit(PagedLoadingFirstPage<SalesOrderViewModel>());
    final result = await _repository.list(
      page: page,
      pageSize: pageSize,
      status: status,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.items.map(OrdersMapper.fromApi).toList();
      emit(
        items.isEmpty
            ? PagedEmpty<SalesOrderViewModel>()
            : PagedSuccess<SalesOrderViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(PagedFailure<SalesOrderViewModel>(result.error));
    }
  }

  Future<void> refresh() => load(page: 1, pageSize: _pageSize, status: _status);
  Future<void> list({int page = 1, int pageSize = 20, String? status}) =>
      load(page: page, pageSize: pageSize, status: status);

  Future<void> loadNextPage() async {
    final current = switch (state) {
      PagedSuccess<SalesOrderViewModel> value => value,
      PagedFailure<SalesOrderViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null ||
        current.page * current.pageSize >= current.total) {
      return;
    }

    emit(
      PagedLoadingNextPage<SalesOrderViewModel>(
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
        PagedSuccess<SalesOrderViewModel>(
          items: result.data.items.map(OrdersMapper.fromApi).toList(),
          page: result.data.page,
          pageSize: result.data.pageSize,
          total: result.data.total,
        ),
      );
    } else {
      emit(PagedFailure<SalesOrderViewModel>(result.error, previousData: current));
    }
  }

  Future<void> loadPreviousPage() async {
    final current = switch (state) {
      PagedSuccess<SalesOrderViewModel> value => value,
      PagedFailure<SalesOrderViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.page <= 1) return;
    await load(
      page: current.page - 1,
      pageSize: current.pageSize,
      status: _status,
    );
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<SalesOrderViewModel>();
    final result = await _repository.get(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(OrdersMapper.fromApi(result.data))
        : AsyncFailure<SalesOrderViewModel>(result.error);
  }

  Future<CommandState<SalesOrderViewModel>> create(
    SalesOrderViewModel input, {
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.create(
          OrdersMapper.toRequest(input),
          context: context,
        );
        return response.isSuccess
            ? ApiSuccess<SalesOrderViewModel>(
                OrdersMapper.fromApi(response.data),
              )
            : ApiFailure<SalesOrderViewModel>(response.error);
      },
      key: 'orders.create',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SalesOrderViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<SalesOrderViewModel>> confirm(
    String id, {
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.confirm(id, context: context);
        return response.isSuccess
            ? ApiSuccess<SalesOrderViewModel>(
                OrdersMapper.fromApi(response.data),
              )
            : ApiFailure<SalesOrderViewModel>(response.error);
      },
      key: 'orders.confirm.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SalesOrderViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<SalesOrderViewModel>> approve({
    required String id,
    required String approvalType,
    required String requestedBy,
    required String decidedBy,
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.approve(
          id,
          ApproveOrderRequest(
            approvalType: approvalType,
            requestedBy: requestedBy,
            decidedBy: decidedBy,
          ),
          context: context,
        );
        return response.isSuccess
            ? ApiSuccess<SalesOrderViewModel>(
                OrdersMapper.fromApi(response.data),
              )
            : ApiFailure<SalesOrderViewModel>(response.error);
      },
      key: 'orders.approve.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SalesOrderViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<SalesOrderViewModel>> cancel(
    String id, {
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.cancel(id, context: context);
        return response.isSuccess
            ? ApiSuccess<SalesOrderViewModel>(
                OrdersMapper.fromApi(response.data),
              )
            : ApiFailure<SalesOrderViewModel>(response.error);
      },
      key: 'orders.cancel.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SalesOrderViewModel>) await refresh();
    return result ?? commandState;
  }
}
