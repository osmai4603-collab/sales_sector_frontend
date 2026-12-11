# ARD-P5-02 — Screen Smoke Tests and Static Analysis

- **Phase/task:** P5 / P5-02
- **Status:** Verified
- **Date:** 2026-12-11

## Decision and implementation

Keep the existing focused screen interaction suites and add `test/screens/integration_screen_smoke_test.dart` to build all ten integrated business screens within the production shell. Existing screen suites cover tabs, drawers, confirmation dialogs, and the `GAP-008`, `GAP-009`, and `GAP-014` restrictions.

## Verification

- Full `flutter test`: 58 tests passed.
- Full `flutter analyze`: 0 errors and 0 warnings. It reports 7 informational lints in pre-existing Stitch sources and `test/customers_screen_test.dart`; the analyzer exits nonzero because those informational findings remain.
- No backend integration or business API behavior was added.
