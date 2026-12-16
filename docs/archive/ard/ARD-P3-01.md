# ARD-P3-01 — Customers Screen

- **Phase/task:** P3 / P3-01 (`SCR-002`)
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Retain UUID-only lookup and local preview behavior until the customer search API gap is resolved; guard customer creation and status changes.

## Implementation and verification

`lib/ui/screens/customers/` implements customer lookup, profile, create drawer, and status confirmation. `test/customers_screen_test.dart` covers UUID routing, status confirmation, and dirty-drawer protection; the integration smoke test covers the shared route. The full suite passes; see [ARD-P5-02](ARD-P5-02.md).
