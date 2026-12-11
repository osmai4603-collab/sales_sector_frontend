# ARD-P2-01 — Reports Screen

- **Phase/task:** P2 / P2-01 (`SCR-010`)
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Combine sales summary, fulfillment backlog, and commercial aging in one routed reports screen with deep-linkable tab and filter state.

## Implementation and verification

`lib/ui/screens/reports/` contains the shared screen and three report tabs. `test/phase2_ready_screens_test.dart` covers report tabs and aging pagination; `test/navigation_shell_test.dart` covers the report tab/query deep link and narrow layout. The narrow header and available-height layout were corrected during P5. The full suite passes; see [ARD-P5-02](ARD-P5-02.md).
