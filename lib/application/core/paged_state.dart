import 'package:sales_api/sales_api.dart';

sealed class PagedState<T> {
  const PagedState();
}

class PagedInitial<T> extends PagedState<T> {
  const PagedInitial();
}

class PagedLoadingFirstPage<T> extends PagedState<T> {
  const PagedLoadingFirstPage();
}

class PagedSuccess<T> extends PagedState<T> {
  const PagedSuccess({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
}

class PagedLoadingNextPage<T> extends PagedState<T> {
  const PagedLoadingNextPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
}

class PagedRefreshing<T> extends PagedState<T> {
  const PagedRefreshing({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
}

class PagedEmpty<T> extends PagedState<T> {
  const PagedEmpty();
}

class PagedFailure<T> extends PagedState<T> {
  const PagedFailure(this.error, {this.previousData});

  final ApiError error;
  final PagedSuccess<T>? previousData;
}
