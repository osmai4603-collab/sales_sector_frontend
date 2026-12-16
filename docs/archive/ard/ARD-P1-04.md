# ARD-P1-04 — Dynamic Session Scope and Route Guards

- **Phase/task:** P1 / P1-04
- **Status:** Approved
- **Date:** 2026-12-17

## Decision

Keep the current protected route mounted in memory while the session-expiry overlay is visible, while deriving tenant, company, user, roles, and permissions from authenticated claims and API user data. Reauthentication is completed only by `AuthService.refreshToken()`; a failed renewal does not emit a restored session.

## Implementation and verification

`SessionController` now owns the active `SessionScope`, `SessionScopeGuard` uses an explicit refresh callback, `AppShell` reads the live scope, and `AppRouter` prevents deep-link access for unauthenticated users or missing route permissions.

`test/session_scope_test.dart` verifies empty default scope and failed reauthentication. Focused session and retry interceptor tests pass.
