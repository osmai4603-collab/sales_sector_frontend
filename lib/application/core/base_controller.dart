import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sales_api/sales_api.dart';

import '../../../ui/widgets/global_error_controller.dart';
import 'command_state.dart';

abstract class BaseController<State> extends Cubit<State> {
  BaseController(super.initialState, {this.globalErrorController});

  final GlobalErrorController? globalErrorController;
  final Map<String, int> _commandGenerations = <String, int>{};
  final Set<String> _runningCommands = <String>{};
  int _commandEpoch = 0;

  bool isCommandRunning([String key = 'default']) =>
      _runningCommands.contains(key);

  void invalidateCommands() {
    _commandEpoch++;
    _runningCommands.clear();
  }

  Future<ApiResult<T>?> runCommand<T>(
    Future<ApiResult<T>> Function() action, {
    String key = 'default',
    bool publishGlobalError = true,
    bool Function(ApiError error)? shouldPublish,
  }) async {
    if (_runningCommands.contains(key)) return null;
    _runningCommands.add(key);
    final generation = (_commandGenerations[key] ?? 0) + 1;
    final commandEpoch = _commandEpoch;
    _commandGenerations[key] = generation;

    try {
      final result = await action();
      if (isClosed ||
          commandEpoch != _commandEpoch ||
          _commandGenerations[key] != generation) {
        return null;
      }
      if (result.isFailure && publishGlobalError) {
        final error = result.error;
        if (shouldPublish?.call(error) ?? shouldPublishGlobalError(error)) {
          publishError(error);
        }
      }
      return result;
    } on ApiError catch (error) {
      if (isClosed ||
          commandEpoch != _commandEpoch ||
          _commandGenerations[key] != generation) {
        return null;
      }
      if (publishGlobalError &&
          (shouldPublish?.call(error) ?? shouldPublishGlobalError(error))) {
        publishError(error);
      }
      return ApiResult<T>.failure(error);
    } catch (error) {
      final apiError = UnknownError(error);
      if (isClosed ||
          commandEpoch != _commandEpoch ||
          _commandGenerations[key] != generation) {
        return null;
      }
      if (publishGlobalError &&
          (shouldPublish?.call(apiError) ??
              shouldPublishGlobalError(apiError))) {
        publishError(apiError);
      }
      return ApiResult<T>.failure(apiError);
    } finally {
      _runningCommands.remove(key);
    }
  }

  Future<CommandState<T>?> runCommandState<T>(
    Future<ApiResult<T>> Function() action, {
    String key = 'default',
    bool publishGlobalError = true,
    bool Function(ApiError error)? shouldPublish,
    void Function(CommandState<T> state)? onState,
  }) async {
    if (isCommandRunning(key)) return null;
    onState?.call(CommandSubmitting<T>());
    final result = await runCommand<T>(
      action,
      key: key,
      publishGlobalError: publishGlobalError,
      shouldPublish: shouldPublish,
    );
    if (result == null) return null;
    final CommandState<T> state = result.isSuccess
        ? CommandSuccess<T>(result.data)
        : CommandFailure<T>(result.error);
    onState?.call(state);
    return state;
  }

  bool shouldPublishGlobalError(ApiError error) {
    if (error is ValidationError ||
        error is ConflictError ||
        error is DomainRuleError) {
      return false;
    }
    return error is NetworkError ||
        error is TimeoutError ||
        error is UncertainResultError ||
        error is AuthError ||
        error is PermissionError ||
        error is ResourceError ||
        error is ServerError ||
        error is UnknownError ||
        (error.statusCode != null && error.statusCode! >= 500);
  }

  void publishError(ApiError error) {
    globalErrorController?.show(
      GlobalErrorData(
        status: error.statusCode ?? 0,
        code: error.code?.toString(),
        message: error.message,
        correlationId: error.correlationId,
      ),
    );
  }

  Map<String, String> fieldErrors(ApiError error) {
    final dynamic errors =
        error.details['fieldErrors'] ?? error.details['errors'];
    if (errors is Map) {
      return errors.map(
        (key, value) => MapEntry(
          key.toString(),
          value is List ? value.join(', ') : value.toString(),
        ),
      );
    }
    return const <String, String>{};
  }
}

abstract class BaseCubit<State> extends BaseController<State> {
  BaseCubit(super.initialState, {super.globalErrorController});
}
