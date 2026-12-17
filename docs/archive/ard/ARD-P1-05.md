# ARD-P1-05 - API Error Contract and Global Error Presentation

- **Phase/task:** P1 / P1-05
- **Status:** Approved
- **Date:** 2026-12-17

## Decision

API failures must preserve the backend contract fields `code`, `message`,
`details`, `correlation_id`, and HTTP status. The network layer must classify
403, 409, and 422 independently and publish only general failures to the global
error controller.

## Implementation

- Expanded typed API errors in `packages/sales_api/lib/src/network/network_error.dart`.
- Added `ConflictError` and `DomainRuleError`.
- Updated `mapDioError()` to extract contract fields and headers.
- Added correlation ID and error code data to `GlobalErrorController`.
- Connected `SalesNetworkApi` to `GlobalErrorController` through dependency injection.
- Added error code rendering to `SalesNoticeBanner` and global error banner.
- Added focused unit and widget coverage for 400, 401, 403, 404, 409, 422, 500,
  correlation headers, and banner presentation.

## Verification

- P1-05 focused unit and widget tests pass: 9 tests.
- Targeted `flutter analyze` found no warnings or errors; it reports only
  8 `use_super_parameters` style suggestions in typed API error constructors.
