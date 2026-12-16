# ARD-P1-03 — GoRouter and Deep Links

- **Phase/task:** P1 / P1-03
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Use `GoRouter` with a `ShellRoute` around the shared shell, `/reports` as the landing route, and named route constants for screen navigation.

## Implementation and verification

`lib/ui/routes/app_router.dart` and `app_routes.dart` map all ten sidebar destinations, customer/product detail routes, and supported query parameters. `test/navigation_shell_test.dart` verifies menu navigation, direct route navigation, query parameters, and the root redirect. The full test suite passes; see [ARD-P5-01](ARD-P5-01.md).
