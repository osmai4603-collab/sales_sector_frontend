import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class CatalogController
    extends BaseController<AsyncViewState<List<SellableItemViewModel>>> {
  CatalogController({
    CatalogRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<CatalogRepository>(),
       super(
         const AsyncInitial(),
         globalErrorController: globalErrorController,
       );

  final CatalogRepository _repository;
  AsyncViewState<SellableItemViewModel> detailState =
      const AsyncInitial<SellableItemViewModel>();
  AsyncViewState<List<UnitOfMeasure>> uomsState =
      const AsyncInitial<List<UnitOfMeasure>>();
  CommandState<SellableItemViewModel> commandState =
      const CommandIdle<SellableItemViewModel>();

  Future<void> load() => list();

  Future<void> list() async {
    emit(const AsyncLoading<List<SellableItemViewModel>>());
    final result = await _repository.listProducts();
    if (isClosed) return;
    if (result.isSuccess) {
      final items = result.data.map(CatalogMapper.fromApi).toList();
      emit(
        items.isEmpty
            ? const AsyncEmpty<List<SellableItemViewModel>>()
            : AsyncSuccess<List<SellableItemViewModel>>(items),
      );
    } else {
      emit(AsyncFailure<List<SellableItemViewModel>>(result.error));
    }
  }

  Future<void> loadUoms() async {
    uomsState = const AsyncLoading<List<UnitOfMeasure>>();
    final result = await _repository.listUoms();
    if (isClosed) return;
    uomsState = result.isSuccess
        ? AsyncSuccess(result.data)
        : AsyncFailure<List<UnitOfMeasure>>(result.error);
  }

  Future<void> get(String id) async {
    detailState = const AsyncLoading<SellableItemViewModel>();
    final result = await _repository.getProduct(id);
    if (isClosed) return;
    detailState = result.isSuccess
        ? AsyncSuccess(CatalogMapper.fromApi(result.data))
        : AsyncFailure<SellableItemViewModel>(result.error);
  }

  Future<CommandState<SellableItemViewModel>> create(
    CreateProductInput input,
  ) async {
    final result = await runCommandState(
      () async {
        final response = await _repository.createProduct(
          CatalogMapper.toRequest(input),
        );
        return response.isSuccess
            ? ApiSuccess<SellableItemViewModel>(
                CatalogMapper.fromApi(response.data),
              )
            : ApiFailure<SellableItemViewModel>(response.error);
      },
      key: 'catalog.create',
      onState: (value) => commandState = value,
    );
    if (result is CommandSuccess<SellableItemViewModel>) {
      await list();
    }
    return result ?? commandState;
  }
}
