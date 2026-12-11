# ARD-P4-01 — Payments & Refunds Screen

- **Phase/task:** P4 / P4-01 (`SCR-009`)
- **Status:** Verified
- **Date:** 2026-12-11

## Decision and implementation

Implemented `PaymentsScreen` inside the existing `AppShell` routing structure. Payment recording and refunds are local UI previews only; no API calls were added. `AllocatePayment` remains disabled with the `GAP-009` notice, and `GAP-015` explains why Cashier mutations are unavailable without `sales.modify`.

Each payment submission creates a fresh client-side `idempotency_key`; the form locks while that attempt is in progress. Payment amounts must be greater than zero, and refunds must be positive and within the selected payment's refundable balance. Monetary inputs, amounts, and payment identifiers use the shared LTR-aware components. Dirty payment/refund forms use the router's leave guard.

## Verification

- `test/screens/payments_screen_test.dart`: payment validation, key generation/locking, refund limits, blocked allocation, Cashier restrictions, navigation, and dirty-form confirmation.
- `test/invoicing_screen_test.dart` and `test/conditional_o2c_routes_test.dart`: linked screens and AppShell routes.
- P4-focused test run: 20 passed.
- Full test suite: 53 passed.
- `flutter analyze lib/ui/screens/payments/ lib/ui/routes/app_router.dart`: no issues found.
