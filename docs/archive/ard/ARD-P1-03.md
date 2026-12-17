# ARD-P1-03 - Secure JWT Storage and Refresh Lifecycle

- **Phase/task:** P1 / P1-03
- **Status:** Approved
- **Date:** 2026-12-17
- **Risk:** High (authentication and session lifecycle)

## Decision

Store access, refresh, ID, and expiry values only in `flutter_secure_storage`, migrate legacy `SharedPreferences` JWT state by removing it, and implement single-flight refresh on one `401` retry.

## Implementation

- Added `flutter_secure_storage ^11.2.0`.
- Added secure access/refresh/ID/expiry storage and legacy `auth_token` cleanup.
- Added `AuthService` with one in-flight refresh operation.
- Updated `AuthRepository` and `SalesClient` to send refresh tokens to `/auth/refresh`.
- Updated `AuthInterceptor` to retry a `401` once with the renewed access token and expire the session only after refresh failure.
- Disabled Dio debug request/response and error logging to prevent JWT or credential disclosure.

## Verification

- `test/core/auth/auth_service_test.dart`: 2 tests passed.
- `test/core/network/token_storage_provider_test.dart`: 2 tests passed.
- Independent G6 security review found one debug-log credential exposure issue; it was fixed by disabling Dio token-bearing request, response, and error logging.
- Full test suite result: 117 passed and 5 failed. The 5 failures are all existing `GlobalErrorController` disposal/`ChangeNotifier` lifecycle failures in shell/screen widget tests, outside P1-03's authentication scope.
