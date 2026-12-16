import '../../../core/di/injection.dart';
import '../../../ui/widgets/global_error_controller.dart';
import '../../core/application_core.dart';
import '../../mappers/mappers.dart';
import '../../models/models.dart';
import '../../../repositories/repositories.dart';

class PricingController
    extends BaseController<AsyncViewState<PricingBreakdownViewModel>> {
  PricingController({
    PricingRepository? repository,
    GlobalErrorController? globalErrorController,
  }) : _repository = repository ?? sl<PricingRepository>(),
       super(
         const AsyncInitial(),
         globalErrorController: globalErrorController,
       );

  final PricingRepository _repository;
  Future<AsyncViewState<PricingBreakdownViewModel>> quote(
    PricingRequestViewModel input,
  ) async {
    emit(const AsyncLoading<PricingBreakdownViewModel>());
    final result = await _repository.quote(PricingMapper.toRequest(input));
    if (isClosed) return state;
    if (result.isSuccess) {
      final value = PricingMapper.fromApi(result.data);
      emit(AsyncSuccess<PricingBreakdownViewModel>(value));
      return AsyncSuccess<PricingBreakdownViewModel>(value);
    }
    final failure = AsyncFailure<PricingBreakdownViewModel>(result.error);
    emit(failure);
    return failure;
  }

  Future<AsyncViewState<PricingBreakdownViewModel>> calculate(
    PricingRequestViewModel input,
  ) => quote(input);

  void reset() {
    emit(const AsyncInitial<PricingBreakdownViewModel>());
  }
}
