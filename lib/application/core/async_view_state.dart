import 'package:sales_api/sales_api.dart';

sealed class AsyncViewState<T> {
  const AsyncViewState();
}

class AsyncInitial<T> extends AsyncViewState<T> {
  const AsyncInitial();
}

class AsyncLoading<T> extends AsyncViewState<T> {
  const AsyncLoading();
}

class AsyncRefreshing<T> extends AsyncViewState<T> {
  const AsyncRefreshing(this.data);

  final T data;
}

class AsyncSuccess<T> extends AsyncViewState<T> {
  const AsyncSuccess(this.data);

  final T data;
}

class AsyncEmpty<T> extends AsyncViewState<T> {
  const AsyncEmpty();
}

class AsyncFailure<T> extends AsyncViewState<T> {
  const AsyncFailure(this.error, {this.previousData});

  final ApiError error;
  final T? previousData;
}
