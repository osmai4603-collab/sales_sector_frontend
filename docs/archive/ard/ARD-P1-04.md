# ARD-P1-04 — Session and Error Guards

- **Phase/task:** P1 / P1-04
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Keep the current protected route mounted in memory while the session-expiry overlay is visible; surface global API errors through the shared shell.

## Implementation and verification

`SessionScopeGuard`, `SessionExpiredModalOverlay`, and `GlobalErrorAlertBanner` implement session and error feedback without persisting form drafts. `test/session_scope_test.dart` and `test/navigation_shell_test.dart` verify expiry/restoration and preservation of entered payment-form state. The full test suite passes; see [ARD-P5-01](ARD-P5-01.md).
