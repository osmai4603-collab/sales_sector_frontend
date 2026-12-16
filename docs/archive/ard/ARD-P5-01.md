# ARD-P5-01 — Navigation, Responsive Shell, and Session Verification

- **Phase/task:** P5 / P5-01
- **Status:** Verified
- **Date:** 2026-12-11

## Decision and implementation

Use widget tests against the production `SalesApp` and `AppRouter` to verify sidebar navigation, direct route entry, responsive shell states, locale/theme switching, and session restoration. `test/navigation_shell_test.dart` covers all ten navigation destinations in each RTL/LTR and light/dark combination, customer/product detail routes, report and delivery query parameters, default route behavior, the `1440x900`, `1100x800`, and `390x844` layouts, and preserving a payment draft through session expiry.

## Verification

- `flutter test test/navigation_shell_test.dart`: all four widget tests pass.
- No render overflow or uncaught framework exception in the tested scenarios.
