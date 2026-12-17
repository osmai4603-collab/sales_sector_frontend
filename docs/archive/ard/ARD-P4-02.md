# ARD-P4-02 — Order-to-Cash and RBAC/SoD Verification

- **Phase/task:** P4 / P4-02
- **Status:** Approved
- **Date:** 2026-12-17

## Decision and implementation

Added automated P4-02 coverage for the complete sales lifecycle and access-control boundaries:

- `test/e2e/o2c_cycle_test.dart` proves a stateful O2C flow from customer and catalog through quotation, order approval and confirmation, delivery, invoice, payment allocation, and return completion.
- The test uses real application Controllers and stateful repository fakes that preserve document status and payment balance across stages.
- `test/e2e/rbac_sod_test.dart` proves SoD in order and invoice approvals, including rejection of creator-as-approver behavior.
- The RBAC suite verifies unauthenticated and read-only direct route access, and confirms sensitive roles can open the orders, deliveries, invoices, payments, and returns routes.

No production behavior change was required for P4-02 because the existing Controller, router, and invoice/order widgets already enforce the tested boundaries.

## Verification

- `flutter test test/e2e/o2c_cycle_test.dart test/e2e/rbac_sod_test.dart`: 6 tests passed.
- `flutter analyze test/e2e/o2c_cycle_test.dart test/e2e/rbac_sod_test.dart lib/ui/routes/app_router.dart lib/ui/screens/orders/order_approvals_panel.dart lib/ui/screens/invoicing/invoicing_screen.dart`: no issues found after the P4-02 lint cleanup.

## Acceptance

- Complete O2C test passes with consistent document states and a fully paid 100 YER balance.
- RBAC and SoD tests pass for direct-route access and sensitive approval actions.

## Approval

- **Decision:** Approved
- **Evidence:** 6 P4-02 tests passed; targeted Flutter analysis reported no issues.
- **Approved by:** Copilot
- **Approval date:** 2026-12-17
