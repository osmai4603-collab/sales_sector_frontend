# ARD-P3-05 — Invoicing and Adjustment Notes

- **Phase/task:** P3 / P3-05 (`SCR-008`)
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Keep invoice and adjustment-note previews in the shared route structure, preserve creator separation-of-duties checks, and expose links to payments and returns.

## Implementation and verification

`lib/ui/screens/invoicing/invoicing_screen.dart` implements invoice/credit/debit note preview and SoD feedback. `test/invoicing_screen_test.dart` covers creator checks, note limits, local note creation, and links to payments/returns. The full suite passes; see [ARD-P5-02](ARD-P5-02.md).
