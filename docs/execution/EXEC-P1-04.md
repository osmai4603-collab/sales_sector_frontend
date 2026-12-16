# EXEC-P1-04 - Execution Record

- **Task:** P1-04 Replace fixed session scope with real session scope
- **Started:** 2026-12-17
- **Status:** Completed

## Scope

- `lib/core/network/session_controller.dart`
- `lib/core/network/token_storage_provider.dart`
- `lib/core/auth/auth_service.dart`
- `lib/ui/layouts/session_scope_guard.dart`
- `lib/ui/layouts/app_shell.dart`
- `lib/ui/layouts/app_top_utility_bar.dart`
- `lib/ui/routes/app_router.dart`
- `lib/ui/screens/orders/sales_orders_screen.dart`
- `lib/ui/screens/invoicing/invoicing_screen.dart`
- `test/session_scope_test.dart`

## Restore Point

Before changes, `SessionScope` used fixed tenant, company, user, and role values. The session guard emitted `SessionEvent.restored` directly from the modal button, and route builders used the fixed scope.

## Result

- Session identity is derived from JWT claims and authenticated `UserAuth` data.
- Fixed scope defaults are removed from shell and route consumers.
- Reauthentication uses `AuthService.refreshToken()` and restores only on success.
- Router redirects unauthenticated or permission-deficient deep links.
- Focused session and retry interceptor tests pass.
