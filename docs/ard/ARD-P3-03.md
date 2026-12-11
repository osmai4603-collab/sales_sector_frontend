# ARD-P3-03 — Sales Orders and Approvals

- **Phase/task:** P3 / P3-03 (`SCR-006`)
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Represent order, fulfillment, invoicing, and payment states separately; enforce the available SoD and irreversible-action feedback in the UI.

## Implementation and verification

`lib/ui/screens/orders/` contains the order screen, status strip, lines table, and approvals panel. `test/ui/screens/orders/sales_orders_screen_test.dart` covers independent states, SoD approval blocking, and cancellation confirmation; route smoke is covered by the final suite. See [ARD-P5-02](ARD-P5-02.md).
