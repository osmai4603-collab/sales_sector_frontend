import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class CustomersController
    extends BaseController<PagedState<CustomerViewModel>> {
  CustomersController({
    CustomersRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<CustomersRepository>(),
       super(
         const PagedInitial(),
         globalErrorController: globalErrorController,
       );

  final CustomersRepository _repository;
  AsyncViewState<CustomerViewModel> detailState =
      const AsyncInitial<CustomerViewModel>();
  CommandState<CustomerViewModel> commandState =
      const CommandIdle<CustomerViewModel>();

  int _page = 1;
  int _pageSize = 20;
  String? _query;
  String? _status;

  Future<void> load({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
  }) async {
    _page = page;
    _pageSize = pageSize;
    _query = query;
    _status = status;
    emit(PagedLoadingFirstPage<CustomerViewModel>());
    final result = await _repository.list(
      page: page,
      pageSize: pageSize,
      query: query,
      status: status,
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.items
          .map(CustomersMapper.fromApi)
          .toList(growable: false);
      emit(
        items.isEmpty
            ? PagedEmpty<CustomerViewModel>()
            : PagedSuccess<CustomerViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(PagedFailure<CustomerViewModel>(result.error));
    }
  }

  Future<void> refresh() =>
      load(page: _page, pageSize: _pageSize, query: _query, status: _status);

  Future<void> loadNextPage() async {
    final current = state;
    if (current is! PagedSuccess<CustomerViewModel>) return;
    emit(
      PagedLoadingNextPage<CustomerViewModel>(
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
    );
    if (isClosed) return;
    if (result.isSuccess) {
      final next = result.data.items.map(CustomersMapper.fromApi).toList();
      final items = [...current.items, ...next];
      emit(
        next.isEmpty
            ? PagedSuccess<CustomerViewModel>(
                items: items,
                page: current.page,
                pageSize: current.pageSize,
                total: current.total,
              )
            : PagedSuccess<CustomerViewModel>(
                items: items,
                page: result.data.page,
                pageSize: result.data.pageSize,
                total: result.data.total,
              ),
      );
    } else {
      emit(
        PagedFailure<CustomerViewModel>(
          result.error,
          previousData: PagedSuccess<CustomerViewModel>(
            items: current.items,
            page: current.page,
            pageSize: current.pageSize,
            total: current.total,
          ),
        ),
      );
    }
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<CustomerViewModel>();
    emit(state);
    final result = await _repository.get(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(CustomersMapper.fromApi(result.data))
        : AsyncFailure<CustomerViewModel>(result.error);
    emit(state);
  }

  Future<CommandState<CustomerViewModel>> create(
    CreateCustomerInput input,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.create(
          CustomersMapper.toRequest(input),
        );
        return response.isSuccess
            ? ApiSuccess<CustomerViewModel>(
                CustomersMapper.fromApi(response.data),
              )
            : ApiFailure<CustomerViewModel>(response.error);
      },
      key: 'customers.create',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<CustomerViewModel>) await refresh();
    return result ?? commandState;
  }

  Future<CommandState<CustomerViewModel>> changeStatus(
    String id,
    String status,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.changeStatus(id, status);
        return response.isSuccess
            ? ApiSuccess<CustomerViewModel>(
                CustomersMapper.fromApi(response.data),
              )
            : ApiFailure<CustomerViewModel>(response.error);
      },
      key: 'customers.status.$id',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<CustomerViewModel>) {
      await refresh();
    }
    return result ?? commandState;
  }

  Future<void> list({
    int page = 1,
    int pageSize = 20,
    String? query,
    String? status,
  }) => load(page: page, pageSize: pageSize, query: query, status: status);
}
