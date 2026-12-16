# ARD-P1-07 — Exact Decimal Money and Currency Places

- **Phase/task:** P1 / P1-07
- **Status:** Approved
- **Date:** 2026-12-17
- **Backend baseline:** `31e4abd`

## Decision

Adopt `DecimalMoney` with signed `BigInt` minor units and an explicit scale for exact financial values. Adopt `CurrencyPlaces.placesFor` for currency-derived decimal places, with 0 places for JPY, 3 places for BHD/KWD/OMR/TND, and 2 places for YER/USD/SAR and unknown three-letter currencies.

## Implementation

- Added `lib/core/utils/decimal_money.dart` with exact parsing, minor-unit construction, aligned addition/subtraction, multiplication, rounding, negative/zero handling, formatting, equality, and scale validation.
- Added `lib/core/utils/currency_places.dart`.
- Updated `SalesMonetaryField` to derive decimal places from `currencyCode` or `currency`, while preserving explicit `decimalPlaces` as a compatibility override.
- Removed fixed currency decimal-place overrides from the pricing grid and quotation unit-price field where the currency code now derives YER's 2-place convention.
- Added focused unit and widget-property tests for 0/2/3 decimal places and exact financial operations.

## Verification

- 16 focused P1-07 tests pass.
- `flutter analyze` reports no P1-07 errors; the repository still reports 19 existing informational lint diagnostics outside this task.
- Independent G6 financial review initially found scale-invariant, `zeroAt`, and JPY separator issues. All three fixes were applied and re-reviewed; no concrete issues remain in those areas.
