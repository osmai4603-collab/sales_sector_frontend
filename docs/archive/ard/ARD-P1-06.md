# ARD-P1-06 — Retry and Idempotency Safety

- **Date:** 2026-12-17
- **Task:** P1-06
- **Status:** Approved

## Decision

Automatic retries are limited to safe read methods (`GET`, `HEAD`, `OPTIONS`).
Unsafe write methods (`POST`, `PUT`, `PATCH`, `DELETE`) are not retried on receive
timeouts or 5xx responses. A connection error may be retried only when a non-empty
`Idempotency-Key` is present. Unconfirmed write failures are marked explicitly as
`uncertain_result` and instruct callers to verify before resubmission.

## Evidence

- Added bounded GET retries for 500 responses with exponential backoff.
- Added no-retry coverage for POST and PATCH across receive timeout and 500, plus DELETE 503.
- Added conditional POST connection retry with `Idempotency-Key`.
- Added uncertain-result coverage for connection and send timeout.
- Added `UncertainResultError` mapping and network error details.
- Targeted network tests passed: 16 tests, 0 failures.

## Gate

- G6 review found one issue for unsafe send timeout; it was fixed and covered.
