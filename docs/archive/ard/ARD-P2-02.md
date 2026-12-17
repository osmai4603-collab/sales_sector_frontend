# ARD-P2-02 - Application Core State Layer

- **Phase/task:** P2 / P2-02
- **Status:** Approved
- **Date:** 2026-12-17

## Decision

Add a reusable application-core state layer using typed `AsyncViewState`,
`PagedState`, and `CommandState`, with `BaseController`/`BaseCubit` command
execution guards and typed `ApiError` integration.

## Implementation

- Added `AsyncInitial`, `AsyncLoading`, `AsyncRefreshing`, `AsyncSuccess`,
  `AsyncEmpty`, and `AsyncFailure`.
- Added paged read states, including first-page loading, next-page loading,
  refreshing, success, empty, and failure.
- Added `CommandIdle`, `CommandSubmitting`, `CommandSuccess`, and
  `CommandFailure`.
- Added `BaseController` double-submit protection by command key.
- Added stale-request invalidation for closed, superseded, or explicitly
  invalidated controllers.
- Added field-error extraction and optional routing of general errors to
  `GlobalErrorController`.
- Kept field-oriented, `422`, `409`, and domain-rule failures out of the global
  banner unless explicitly configured.

## Verification

- [x] `lib/application/core/` contains all required state variants.
- [x] Unit tests cover loading, refreshing, success, empty, failure, paged
  states, command states, and stale-result suppression.
- [x] Unit tests verify double-submit protection across the same command key.
- [x] Unit tests verify independent command keys and field-error extraction.
- [x] Unit tests verify global-error routing and `409` field-oriented handling.
- [x] The focused P2-02 test suite passes.
- [x] `flutter analyze lib/application/core test/application/core/application_core_test.dart`
  reports no issues.

## Acceptance checklist

- [x] `lib/application/core/` provides loading, error, empty, success, refresh,
  paging, and submitting states.
- [x] `BaseController` prevents double submit and invalidates stale results.
- [x] General API failures integrate with `GlobalErrorController`.
- [x] Field errors remain available through typed `ApiError.details`.
- [x] P2-01 is approved and is the dependency for this task.
