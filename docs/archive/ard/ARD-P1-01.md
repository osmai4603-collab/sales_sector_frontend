# ARD-P1-01 — Document and Contract Baseline Alignment

- **Phase/task:** P1 / P1-01
- **Status:** Approved
- **Date:** 2026-12-17
- **Backend baseline:** `31e4abd`

## Decision

Adopt commit `31e4abd` as the canonical backend contract baseline for `docs/ui-requirements/` and close only the documented GET capability gaps that are disproven by the OpenAPI contract and `SalesClient`.

## Implementation and verification

- `docs/ui-requirements/README.md` identifies `31e4abd` consistently with `docs/README.md`.
- `GAP-001` is closed because OpenAPI defines list/detail GET routes for customers, quotations, orders, deliveries, invoices, payments, and returns.
- `GAP-002` is closed because OpenAPI defines `GET /api/v1/uoms` and `CatalogApi.listUoms` is the matching SalesClient surface.
- The matching table in `docs/ui-requirements/README.md` covers customers, catalog/UOM, quotations, orders, fulfillment, invoicing, payments, returns, reports, and observability.
- Recorded differences remain explicit: unpaginated product GET (`GAP-003`) and report parameters not documented by OpenAPI.
- Verification found no remaining stale `8b59712` references in `docs/ui-requirements/`.
- The task changed documentation under `docs/ui-requirements/` and no Dart or `packages/sales_api/` source.
