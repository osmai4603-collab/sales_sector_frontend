# ARD-P1-05 — SalesApp Router and UI State

- **Phase/task:** P1 / P1-05
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Compose the application with `MaterialApp.router`; hold locale and theme selection in `AppUiStateController` and persist theme preference only.

## Implementation and verification

`lib/app/sales_app.dart` configures localization, light/dark themes, and `AppRouter`. `test/widget_test.dart` verifies language switching; `test/navigation_shell_test.dart` verifies `ar`/`en`, RTL/LTR direction, and light/dark mode. The full suite passes; see [ARD-P5-01](ARD-P5-01.md).
