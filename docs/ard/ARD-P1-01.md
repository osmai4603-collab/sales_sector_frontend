# ARD-P1-01 — Shared Theme and Design Tokens

- **Phase/task:** P1 / P1-01
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Use the shared `SalesCoreTheme` and semantic `SalesThemeTokens` instead of per-screen palettes, preserving light/dark themes and standard/compact density.

## Implementation and verification

Theme tokens and shared widgets live under `lib/core/themes/` and `lib/core/widgets/`. `test/theme_test.dart` verifies palette, typography, spacing, contrast, numeric direction, and shared control behavior. The full suite passes; repository analysis has no errors or warnings. See [ARD-P5-02](ARD-P5-02.md) for final gate output.
