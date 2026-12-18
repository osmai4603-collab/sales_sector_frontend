import 'package:sales_api/sales_api.dart';

import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class ReportsController extends BaseController<AsyncViewState<Object>> {
  ReportsController({
    ReportsRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<ReportsRepository>(),
       super(
         const AsyncInitial(),
         globalErrorController: globalErrorController,
       );

  final ReportsRepository _repository;

  DateTime? _lastSuccessfulFetchAt;

  DateTime? get lastSuccessfulFetchAt => _lastSuccessfulFetchAt;

  Future<AsyncViewState<SalesSummaryViewModel>> loadSalesSummary({
    required DateTime from,
    required DateTime to,
  }) async {
    emit(const AsyncLoading<Object>());
    final result = await _repository.salesSummary(from: from, to: to);
    if (isClosed) return AsyncInitial<SalesSummaryViewModel>();
    if (result.isSuccess) {
      final value = ReportsMapper.salesSummaryFromApi(result.data);
      _recordSuccessfulFetch();
      final success = AsyncSuccess<SalesSummaryViewModel>(value);
      emit(success);
      return success;
    }
    final failure = AsyncFailure<SalesSummaryViewModel>(result.error);
    emit(failure);
    return failure;
  }

  Future<AsyncViewState<SalesSummaryViewModel>> salesSummary({
    required DateTime from,
    required DateTime to,
  }) => loadSalesSummary(from: from, to: to);

  Future<AsyncViewState<FulfillmentBacklog>> loadFulfillmentBacklog() async {
    emit(const AsyncLoading<Object>());
    final result = await _repository.fulfillmentBacklog();
    if (isClosed) return AsyncInitial<FulfillmentBacklog>();
    if (result.isSuccess) {
      _recordSuccessfulFetch();
      final success = AsyncSuccess<FulfillmentBacklog>(result.data);
      emit(success);
      return success;
    }
    final failure = AsyncFailure<FulfillmentBacklog>(result.error);
    emit(failure);
    return failure;
  }

  Future<AsyncViewState<FulfillmentBacklog>> fulfillmentBacklog() =>
      loadFulfillmentBacklog();

  Future<AsyncViewState<List<CommercialAgingViewModel>>> loadCommercialAging({
    int page = 1,
    int pageSize = 50,
  }) async {
    emit(const AsyncLoading<Object>());
    final result = await _repository.commercialAging(
      page: page,
      pageSize: pageSize,
    );
    if (isClosed) return AsyncInitial<List<CommercialAgingViewModel>>();
    if (result.isSuccess) {
      final items = result.data
          .map(ReportsMapper.commercialAgingFromApi)
          .toList();
      _recordSuccessfulFetch();
      final success = items.isEmpty
          ? const AsyncEmpty<List<CommercialAgingViewModel>>()
          : AsyncSuccess<List<CommercialAgingViewModel>>(items);
      emit(success);
      return success;
    }
    final failure = AsyncFailure<List<CommercialAgingViewModel>>(result.error);
    emit(failure);
    return failure;
  }

  Future<AsyncViewState<List<CommercialAgingViewModel>>> commercialAging({
    int page = 1,
    int pageSize = 50,
  }) => loadCommercialAging(page: page, pageSize: pageSize);

  void _recordSuccessfulFetch() {
    _lastSuccessfulFetchAt = DateTime.now();
  }
}
