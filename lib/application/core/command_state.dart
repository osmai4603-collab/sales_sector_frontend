import 'package:sales_api/sales_api.dart';

sealed class CommandState<T> {
  const CommandState();
}

class CommandIdle<T> extends CommandState<T> {
  const CommandIdle();
}

class CommandSubmitting<T> extends CommandState<T> {
  const CommandSubmitting();
}

class CommandSuccess<T> extends CommandState<T> {
  const CommandSuccess(this.result);

  final T result;
}

class CommandFailure<T> extends CommandState<T> {
  const CommandFailure(this.error);

  final ApiError error;
}
