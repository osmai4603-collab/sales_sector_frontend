# ARD-P4-02 — Sales Returns Screen

- **Phase/task:** P4 / P4-02 (`SCR-011`)
- **Status:** Verified
- **Date:** 2026-12-11

## Decision and implementation

Implemented `SalesReturnsScreen` inside the existing `AppShell` routing structure, with a responsive four-stage lifecycle stepper (`Requested` → `Approved` → `Inspected` → `Completed`) using both icons and text labels. A completed return shows the automatically generated credit note and links to `/invoices`.

`RejectReturn` remains disabled with a notice explaining the `GAP-008` permission conflict between `sales.modify` and `sales.approve`. No API calls were added.

## Verification

- `test/screens/sales_returns_screen_test.dart`: lifecycle labels/icons, completed credit note, blocked rejection, and invoice navigation.
- `test/conditional_o2c_routes_test.dart`: AppShell route and return-to-invoice navigation.
- P4-focused test run: 20 passed.
- Full test suite: 53 passed.
- `flutter analyze lib/ui/screens/returns/ lib/ui/routes/app_router.dart`: no issues found.
