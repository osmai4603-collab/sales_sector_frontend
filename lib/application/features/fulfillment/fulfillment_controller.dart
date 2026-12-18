import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class FulfillmentController
    extends BaseController<PagedState<DeliveryViewModel>> {
  FulfillmentController({
    FulfillmentRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<FulfillmentRepository>(),
       super(
         const PagedInitial(),
         globalErrorController: globalErrorController,
       );

  final FulfillmentRepository _repository;
  AsyncViewState<DeliveryViewModel> detailState =
      const AsyncInitial<DeliveryViewModel>();
  CommandState<DeliveryViewModel> commandState =
      const CommandIdle<DeliveryViewModel>();
  int _pageSize = 20;
  String? _orderId;

  Future<void> load({int page = 1, int pageSize = 20, String? orderId}) async {
    _pageSize = pageSize;
    _orderId = orderId;
    emit(PagedLoadingFirstPage<DeliveryViewModel>());
    final result = await _repository.list(
      page: page,
      pageSize: pageSize,
      orderId: orderId,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.items.map(FulfillmentMapper.fromApi).toList();
      emit(
        items.isEmpty
            ? PagedEmpty<DeliveryViewModel>()
            : PagedSuccess<DeliveryViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(PagedFailure<DeliveryViewModel>(result.error));
    }
  }

  Future<void> refresh() =>
      load(page: 1, pageSize: _pageSize, orderId: _orderId);
  Future<void> list({int page = 1, int pageSize = 20, String? orderId}) =>
      load(page: page, pageSize: pageSize, orderId: orderId);

  Future<void> loadNextPage() async {
    final current = switch (state) {
      PagedSuccess<DeliveryViewModel> value => value,
      PagedFailure<DeliveryViewModel> value => value.previousData,
      _ => null,
    };
    if (current == null || current.items.length >= current.total) return;
    emit(
      PagedLoadingNextPage<DeliveryViewModel>(
        items: current.items,
        page: current.page,
        pageSize: current.pageSize,
        total: current.total,
      ),
    );
    final result = await _repository.list(
      page: current.page + 1,
      pageSize: current.pageSize,
      orderId: _orderId,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final next = result.data.items.map(FulfillmentMapper.fromApi).toList();
      emit(
        PagedSuccess<DeliveryViewModel>(
          items: [...current.items, ...next],
          page: next.isEmpty ? current.page : result.data.page,
          pageSize: result.data.pageSize,
          total: next.isEmpty ? current.items.length : result.data.total,
        ),
      );
    } else {
      emit(
        PagedFailure<DeliveryViewModel>(result.error, previousData: current),
      );
    }
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<DeliveryViewModel>();
    final result = await _repository.get(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(FulfillmentMapper.fromApi(result.data))
        : AsyncFailure<DeliveryViewModel>(result.error);
  }

  Future<CommandState<DeliveryViewModel>> record(
    String orderId,
    DeliveryViewModel input, {
    RequestContext? context,
  }) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.record(
          orderId,
          FulfillmentMapper.toRequest(input),
          context: context,
        );
        return response.isSuccess
            ? ApiSuccess<DeliveryViewModel>(
                FulfillmentMapper.fromApi(response.data),
              )
            : ApiFailure<DeliveryViewModel>(response.error);
      },
      key: 'fulfillment.record.$orderId',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<DeliveryViewModel>) await refresh();
    return result ?? commandState;
  }
}
