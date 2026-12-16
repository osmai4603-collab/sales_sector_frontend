# ARD-P1-02 - Environment Configuration and Production Network Safety

- **Phase/task:** P1 / P1-02
- **Status:** Approved
- **Date:** 2026-12-17

## Decision

Environment selection and API configuration must come from explicit
`--dart-define` values. Localhost is permitted only in `dev`; `staging` and
`prod` require an absolute remote HTTP(S) API URL.

## Implementation

- Added `AppEnvironment` and `AppConfig` in `lib/core/config/app_config.dart`.
- Added explicit validation for `APP_ENV` and `API_BASE_URL`.
- Updated `main.dart` and `configureDependencies` to use `AppConfig`.
- Removed the localhost fallback from release/dependency initialization.
- Updated README run/build examples to include `APP_ENV`.
- Added configuration unit coverage in `test/core/config/app_config_test.dart`.

## Verification

- Focused P1-02 and dependency-injection tests passed: 6 tests.
- Targeted `flutter analyze` for changed P1-02 Dart files passed with no issues.
- Full-project analysis reported 7 existing informational issues outside
  P1-02 files.
