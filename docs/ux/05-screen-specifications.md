# Screen Catalogue and Specification Index

## Document control

- Product/project: `sales_backend` — Order-to-Cash Modular Monolith
- Artifact ID: `UX-DOC-SCREENS`
- Version / status: `0.2.1` / `Draft` (P3-03 reconciliation)
- Last reviewed: `2026-12-18`
- Detailed screen specs stored in: this file (Section 5)
- Sources and versions:
  - [`docs/ui-requirements/04-ia-and-screens.md`](../ui-requirements/04-ia-and-screens.md) (`v1.0.0`, commit `8b59712`)
  - [`docs/ui-requirements/05-contracts-and-boundaries.md`](../ui-requirements/05-contracts-and-boundaries.md) (`v1.0.0`, commit `8b59712`)
  - [`docs/ui-requirements/07-registers-and-validation.md`](../ui-requirements/07-registers-and-validation.md) (`v1.0.0`, commit `8b59712`)
  - [`docs/ux/03-information-architecture.md`](03-information-architecture.md) (`v0.1.1`) & [`docs/ux/04-navigation-and-flows.md`](04-navigation-and-flows.md) (`v0.1.1`)

## 1. Screen coverage summary

- **Total in-scope screens:** 11 (`UX-SCR-001`..`UX-SCR-011`, preserving upstream `SCR-001`..`SCR-011`).
- **Readiness breakdown:**
  - `Ready` (backend-verified & decisions closed): `UX-SCR-001` (Session & Scope Guard), `UX-SCR-003` (Catalog Read-only; `GAP-003` client-side mitigation), `UX-SCR-004` (Pricing Simulator, `GAP-004` PascalCase note), `UX-SCR-010` (Reports).
  - `Ready with conditions`: `UX-SCR-002`, `UX-SCR-005`, `UX-SCR-006`, `UX-SCR-008`, `UX-SCR-009`, `UX-SCR-011` for the P1-P3 capabilities closed by evidence. Remaining conditions are outside the P1-P3 scope (`GAP-007`, `GAP-010`, `GAP-011`, `GAP-014`) where applicable.
  - `Conditional (implementation-contract notes)`: `UX-SCR-009` allocation is supported but server-authoritative (no `OpenBalance` in invoice contract; one invoice per allocation request; UI may batch sequentially). `UX-SCR-011` reject is supported but the API accepts no rejection-reason body.
- **Platform coverage:** Desktop-primary Responsive Web (`>= 1024px`); adaptive secondary (`< 1024px`).
- **Locale/theme coverage:** Arabic (`ar`, `RTL`, initial & fallback) and English (`en`, `LTR`); Light and Dark themes (first-class).

## 2. Screen catalogue

| Screen ID | Upstream ID | Screen name | User task/outcome | User group/permission | Platform/form factor | Entry route | Exit route(s) | Requirement IDs | Journey IDs | Specification status | Validation IDs |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `UX-SCR-001` | `SCR-001` | Session & Scope Guard (Shell) | Verify JWT, display `TenantID`/`CompanyID`, handle `401`/`403` | `ACT-001`..`005` (`ACT-006`/`007` CLI-only `GAP-013`) | Desktop Web (Primary) + Adaptive | `UX-NAV-001` | Intended route | `UIR-001`, `UIR-002`, `NFR-001`, `NFR-002` | All | `Ready` (`DEC-001`, `DEC-002` Approved) | `UX-VAL-005`, `UX-VAL-009` |
| `UX-SCR-002` | `SCR-002` | Customer Lookup & Onboarding | Lookup by UUID, create customer, change status | `ACT-001`, `002` (`sales.read`/`create`/`modify`) | Desktop Web (Primary) | `UX-NAV-003` | `UX-NAV-006`, `UX-NAV-007` | `UIR-003`..`005` | `UX-JNY-008` | `Conditional` (`GAP-001`, `GAP-004`, `GAP-005`) | `UX-VAL-002`, `UX-VAL-004` |
| `UX-SCR-003` | `SCR-003` | Product Catalog & Creation | Browse/inspect sellable items, create product | `ACT-001`..`005` (read), `ACT-002` (create) | Desktop Web (Primary) + Adaptive | `UX-NAV-004` | `UX-NAV-005` | `UIR-006`, `UIR-007` | `UX-JNY-001` | `Ready` (Read; `GAP-003`) / `Conditional` (Create: `GAP-002`, `GAP-004`) | `UX-VAL-001`, `UX-VAL-006` |
| `UX-SCR-004` | `SCR-004` | Pricing Simulator | Simulate line/doc pricing, discounts, taxes, approval flag | `ACT-001`..`003` (`sales.read` / `pricing.read`) | Desktop Web (Primary) | `UX-NAV-005` | `UX-NAV-006`, `UX-NAV-007` | `UIR-008`, `NFR-003` | `UX-JNY-001` | `Ready` (`GAP-004`) | `UX-VAL-001`, `UX-VAL-007` |
| `UX-SCR-005` | `SCR-005` | Quotation Workspace | Create & confirm quotation before `ValidUntil` | `ACT-001`, `002` (`sales.create`/`modify`) | Desktop Web (Primary) | `UX-NAV-006` | `UX-NAV-003` | `UIR-009`, `UIR-010` | `UX-JNY-009` | `Conditional` (`GAP-001`, `GAP-004`, `GAP-005`, `GAP-014`) | `UX-VAL-002` |
| `UX-SCR-006` | `SCR-006` | Sales Order & Approval Workspace | Create, approve (SoD), confirm, cancel sales order | `ACT-001`, `002` (`sales.create`/`approve`/`modify`) | Desktop Web (Primary) + Adaptive (Approvals) | `UX-NAV-007` | `UX-NAV-008`, `UX-NAV-009` | `UIR-011`..`015`, `NFR-004` | `UX-JNY-003` | `Conditional` (`GAP-001`, `GAP-005`, `GAP-007`, `GAP-010`, `GAP-011`) | `UX-VAL-002`, `UX-VAL-003`, `UX-VAL-004` |
| `UX-SCR-007` | `SCR-007` | Delivery Recording | Record partial/full immutable delivery for confirmed order | `ACT-002` (`sales.modify`) | Desktop Web (Primary) | `UX-NAV-008` | `UX-NAV-007`, `UX-NAV-009` | `UIR-016`, `NFR-004` | `UX-JNY-004` | `Ready` (`GAP-001`/`005` Closed) | `UX-VAL-004` |
| `UX-SCR-008` | `SCR-008` | Invoicing & Adjustment Notes | Create draft invoice, approve/post (SoD), credit/debit notes | `ACT-001`, `002` (`sales.create`/`approve`/`modify`) | Desktop Web (Primary) | `UX-NAV-009` | `UX-NAV-010`, `UX-NAV-011` | `UIR-017`..`020`, `NFR-004` | `UX-JNY-005` | `Conditional` (`GAP-001`, `GAP-005`) | `UX-VAL-003`, `UX-VAL-004` |
| `UX-SCR-009` | `SCR-009` | Payments, Allocation & Refunds | Record payment/advance, refund, allocate to posted invoices | `sales.read` (list/detail); `ACT-002`/`ACT-004` (`sales.payment.record` for payment/advance/allocate); `ACT-002` (`sales.modify` for refund) | Desktop Web (Primary) | `UX-NAV-010` | `UX-NAV-009` | `UIR-021`..`024`, `NFR-003` | `UX-JNY-006` | `Ready with conditions` (`GAP-001`/`009`/`015` Closed; allocation is server-authoritative, 1 invoice per request) | `UX-VAL-004`, `UX-VAL-005` |
| `UX-SCR-010` | `SCR-010` | Sales Operations & Aging Reports | View sales summary, backlog, commercial aging | `ACT-001`..`005` (`sales.read`) | Desktop Web (Primary) + Adaptive | `UX-NAV-002` | `UX-NAV-004`, `UX-NAV-007` | `UIR-025`..`027`, `UIR-033`, `NFR-005` | `UX-JNY-002` | `Ready` | `UX-VAL-001`, `UX-VAL-006`, `UX-VAL-008` |
| `UX-SCR-011` | `SCR-011` | Sales Returns Lifecycle | Request, approve, inspect, complete, reject return | `sales.read` (list/detail); `ACT-001` (`sales.create`); `ACT-002` (`sales.approve`/`modify`; reject uses `sales.approve`) | Desktop Web (Primary) | `UX-NAV-011` | `UX-NAV-009` | `UIR-028`..`032` | `UX-JNY-007` | `Ready with conditions` (`GAP-001`/`005`/`008` Closed; reject API has no reason body) | `UX-VAL-003`, `UX-VAL-004` |

## 3. Screen relationships and state strategy

- **In-screen states:** `Loading`, `Empty`, `No Results`, `Populated`, `Validation Error` (`422`), `Conflict` (`409`), `Permission / SoD Blocked` (`403`), `Timeout / 5xx` (`NFR-002`, `NFR-004`), `Offline`.
- **Shared shell:** `UX-SCR-001` wraps `UX-SCR-002`..`011` with persistent top utility bar (`TenantID`/`CompanyID`, Locale `ar`/`en`, Theme `Light`/`Dark`, User/Session) and collapsible start-side navigation.
- **Cross-screen rules:** Monetary inputs/displays enforce `CurrencyPlaces` (`3`/`0`/`2`, `NFR-003`) with `tabular-nums` and `dir="ltr"` isolation; dates use Gregorian `YYYY-MM-DD` in `Asia/Aden` (`UX-DEC-007`).

## 4. Screen coverage review

- **Capabilities without UI screens (justified):**
  - `GAP-012` (`audit.read` for `ACT-005`): No HTTP endpoint exists.
  - `GAP-013` (`system.admin`, `integration.retry`, `integration.reconcile` for `ACT-006`/`ACT-007`): Managed via `cmd/admin` CLI; no HTTP endpoints.
  - `GAP-011` (`credit` exposure lookup): No HTTP endpoint; credit blocks surface only on `CreateOrder` (`409 credit_blocked`).

---

## 5. Detailed specifications

### `UX-SCR-001` (`SCR-001`) — Session & Scope Guard (Shell)

- **Document control:** `UX-SCR-001` | `Draft` | `ACT-001`..`005` (`ACT-006`/`007` CLI-only) | Desktop Web (Primary) + Adaptive | `UIR-001`, `UIR-002`, `NFR-001`, `NFR-002` | Route `UX-NAV-001`.

1. **Purpose & outcome:** Ensure valid JWT session, display active `TenantID` & `CompanyID`, and intercept `401`/`403`/`5xx` globally. Non-goal: user/role management (`GAP-013`).
2. **Content & hierarchy:** (1) Primary: Child route canvas; (2) Supporting: Top utility bar (`TenantID`/`CompanyID` badge, Locale switcher, Theme toggle, User menu); (3) Secondary: Collapsible sidebar (`UX-IA-001`..`014`); (4) Critical: Global `401`/`403`/`5xx` alert banner.
3. **Layout regions & density:** Fixed `56px` top bar, `250px` start-side sidebar (collapses to `64px` rail on `1024px–1279px`, drawer `< 1024px`), fluid main canvas (`max-width: 1440px`).
4. **Components & behavior:**

| Component ID | Role | Variant | Trigger | Preconditions | Result | Feedback/validation | Failure/recovery |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `UX-CMP-001` | App Shell & Sidebar | Expanded/Rail/Drawer | Click nav item / toggle | Valid JWT | Navigates to `UX-NAV-*` | Active route highlight | Dirty-form guard blocks accidental leave |
| `UX-CMP-006` | Error & Correlation Banner | Page-level Alert | Any `403`/`5xx` response | Response includes `correlation_id` | Displays message + copy button | `Copied` toast | Non-technical text (`XCON-003`) |

1. **Actions:** Primary: Re-authenticate via External OIDC/IdP modal or redirect on `401` (`UX-DEC-004` Approved); Secondary: Switch locale (`ar`/`en`), toggle theme (`Light`/`Dark`), copy `correlation_id`; Disabled: Unsupported `GAP-012`/`013` items excluded.
2. **Screen states:**

| State | Trigger | Behavior | Available actions | Recovery | Applicable? |
| --- | --- | --- | --- | --- | --- |
| Authenticated | Valid JWT | Renders shell + child route | Nav, Locale, Theme | — | Yes |
| `401` Expired | Missing/expired JWT | Halts requests; preserves form in memory (`UX-DEC-005`) | OIDC/IdP modal re-auth (`UX-DEC-004`) | Resume in-memory state after re-auth | Yes |
| `403` / `5xx` | RBAC/SoD or server error | Shows `UX-CMP-006` with `correlation_id` | Copy ID, Dismiss, Retry (safe reads) | Contact support with ID | Yes |

1. **Navigation:** Entry: Any protected route; Exit: Intended route; Back: Block back into stale state after `401`; Unsaved work: Memory-only during session, no persistent local storage (`UX-DEC-005` Approved).
2. **Responsive & platform:** `>= 1280px` expanded sidebar; `1024–1279px` rail; `< 1024px` off-canvas drawer; `320px` reflow supported.
3. **Localization & accessibility:** `dir="rtl"` (`ar` initial/fallback) / `dir="ltr"` (`en`); skip-to-content link; `nav` landmark; `aria-live="assertive"` for `401`/`5xx`.
4. **Validation & traceability:** `AC-001`, `AC-002`; `UX-VAL-005`, `UX-VAL-009`; `DEC-001` & `DEC-002` Closed (`Approved`).

---

### `UX-SCR-002` (`SCR-002`) — Customer Lookup & Onboarding (`Conditional`: `GAP-001`, `GAP-004`, `GAP-005`)

- **Document control:** `UX-SCR-002` | `Draft` | `ACT-001` (`sales.read`/`create`), `ACT-002` (`sales.modify`) | Desktop Web | `UIR-003`..`005` | `UX-JNY-008` | `UX-NAV-003`.

1. **Purpose & outcome:** Look up customer by UUID (`Ready`), create new customer (`Conditional`), and change status (`Active`/`Suspended`/`Blocked`).
2. **Content & hierarchy:** (1) Primary: Customer profile card (`CustomerCode`, `Name`, `DefaultCurrency`, `PaymentTermsDays`, `Status`, `Addresses[]`); (2) Supporting: UUID lookup bar; (3) Secondary: Create Customer drawer; (4) Critical: `GAP-001` list-unavailable notice & missing `IsBillingDefault` credit warning.
3. **Layout regions & density:** Header with UUID search + `Create Customer` CTA; 2-column profile summary + addresses list (`Standard` density).
4. **Components & behavior:**

| Component ID | Role | Variant | Trigger | Preconditions | Result | Feedback/validation | Failure/recovery |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `UX-CMP-008` | Blocker Notice | Warning | Page load | `GAP-001` open | Explains UUID-only lookup | Static | Disappears when `GAP-001` closes |
| `UX-CMP-002` | Create / Save CTA | Primary | Submit form | `sales.create` | Calls `POST /api/v1/customers` | Locks button (`NFR-004`); `422` inline | Timeout: block auto-retry |
| `UX-CMP-007` | Status Confirm Modal | Danger | Change to `Suspended`/`Blocked` | `sales.modify` | Calls `PATCH .../status` | Warns new sales blocked | Cancel preserves `Active` |

1. **Actions:** Primary: `Create Customer`; Secondary: `Lookup by UUID`, `Change Status`; Destructive: `Suspend`/`Block` (modal required); Disabled: `Create`/`Change Status` if lacking permission.
2. **Screen states:**

| State | Trigger | Behavior | Available actions | Recovery | Applicable? |
| --- | --- | --- | --- | --- | --- |
| Initial / Empty | No UUID entered | Shows UUID prompt + `GAP-001` notice | Lookup, Create | — | Yes |
| Loading | Lookup or submit | Skeleton / locked button (`aria-busy`) | None | — | Yes |
| Found / Populated | `200` on `GET` | Profile + `IsBillingDefault` check | Change Status, New Order | — | Yes |
| Not Found (`404`) | Unknown UUID | Inline not-found message preserving UUID | Edit UUID, Clear | Retry | Yes |
| Validation (`422`) | Bad currency/terms | Inline field errors preserving input | Fix & resubmit | — | Yes |

1. **Navigation:** Entry: `UX-IA-004`; Exit: `UX-NAV-006`, `UX-NAV-007`; Dirty-form leave guard on create drawer.
2. **Responsive & platform:** `>= 1024px` 2-col profile; `< 1024px` stacked cards.
3. **Localization & accessibility:** `dir="ltr"` `<bdi>` for UUIDs & `CustomerCode`; `ar`/`en` labels; focus trap in `UX-CMP-007`.
4. **Validation & traceability:** `AC-003`..`005`; `UX-VAL-002`, `UX-VAL-004`; Risks: `GAP-001`, `GAP-004` (`PascalCase`), `GAP-005`.

---

### `UX-SCR-003` (`SCR-003`) — Product Catalog & Creation (`Ready` Read / `Conditional` Create: `GAP-002`, `GAP-004`)

- **Document control:** `UX-SCR-003` | `Draft` | `ACT-001`..`005` (read), `ACT-002` (`sales.modify` create) | Desktop Web + Adaptive | `UIR-006`, `UIR-007` | `UX-JNY-001` | `UX-NAV-004`.

1. **Purpose & outcome:** Browse/filter sellable products (`GET /api/v1/products`), inspect detail, and create items (`Conditional`).
2. **Content & hierarchy:** (1) Primary: Catalog table (`SKU`, `Name`, `ItemType`, `TaxCode`, `IsSellable`); (2) Supporting: Client-side search & `ItemType` filter; (3) Secondary: Detail side panel (`ItemRef`, `BaseUOMID`); (4) Critical: `GAP-002` UOM notice on Create.
3. **Layout regions & density:** Filter toolbar + `Compact`/`Standard` toggleable table + slide-over detail/create drawer.
4. **Components & behavior:**

| Component ID | Role | Variant | Trigger | Preconditions | Result | Feedback/validation | Failure/recovery |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `UX-CMP-003` | Catalog Table | Compact/Standard | Page load / filter | `sales.read` | Client-side virtualized list (`GAP-003`) | Row select opens detail | Empty/No-results state |
| `UX-CMP-002` | Create Product | Primary | Submit drawer | `sales.modify` | `POST /api/v1/products` | Requires `TaxCode` if `IsSellable` | `422` `InvalidUnitOfMeasure` |

1. **Actions:** Primary: `Create Product` (`ACT-002`); Secondary: `Filter`, `Inspect Detail`, `Open in Pricing Simulator`; Disabled: Create disabled for read-only roles.
2. **Screen states:** `Loading`, `Empty` (no sellable items), `No Results` (filter mismatch with Reset CTA), `Populated`, `Validation Error (422)` (`BaseUOMID`/`TaxCode`), `Error (5xx)`.
3. **Navigation:** Entry: `UX-IA-005`; Exit: `UX-NAV-005` (`Pricing Simulator`); Dirty-form guard on create drawer.
4. **Responsive & platform:** `>= 1024px` table + side panel; `< 1024px` horizontal table scroll + full-width drawer.
5. **Localization & accessibility:** `<th scope="col">`, `dir="ltr"` for `SKU`/`BaseUOMID`, `ar`/`en` labels.
6. **Validation & traceability:** `AC-006`, `AC-007`; `UX-VAL-001`, `UX-VAL-006`; Risks: `GAP-002`, `GAP-003` (unpaginated), `GAP-004` (`PascalCase`).

---

### `UX-SCR-004` (`SCR-004`) — Pricing Simulator (`Ready`, `GAP-004` PascalCase note)

- **Document control:** `UX-SCR-004` | `Draft` | `ACT-001`..`003` (`sales.read` / `pricing.read`) | Desktop Web | `UIR-008`, `NFR-003` | `UX-JNY-001` | `UX-NAV-005`.

1. **Purpose & outcome:** Simulate line/document pricing, discounts, taxes, and surface `RequiresDiscountApproval` before creating quotes/orders.
2. **Content & hierarchy:** (1) Primary: Sticky breakdown summary (`Subtotal`, `LineDiscountTotal`, `DocumentDiscountTotal`, `TaxTotal`, `Total`); (2) Supporting: Editable line grid; (3) Critical: Amber `RequiresDiscountApproval` warning badge.
3. **Layout regions & density:** 2-column layout (`>= 1280px`: 8-col line grid + 4-col sticky summary); `Standard` density.
4. **Components & behavior:**

| Component ID | Role | Variant | Trigger | Preconditions | Result | Feedback/validation | Failure/recovery |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `UX-CMP-004` | Monetary Input | `CurrencyPlaces` | Edit price/discount | Valid currency | Exact decimal string | Rejects invalid precision | Inline error |
| `UX-CMP-002` | Calculate Quote | Primary | Click Calculate | `>= 1` valid line | `POST /api/v1/pricing/quotes` | Updates breakdown | `422 ErrInvalidPricingAmount` |
| `UX-CMP-005` | Approval Badge | Warning | `RequiresDiscountApproval == true` | Result received | Shows manager approval warning | Icon + text (`WCAG 1.4.1`) | — |

1. **Actions:** Primary: `Calculate Quote`; Secondary: `Add/Remove Line`, `Reset`; Reversible: Resettable anytime (no persistence).
2. **Screen states:** `Idle`, `Calculating`, `Result` (with/without approval warning), `Validation Error (422)`, `Error (5xx)`.
3. **Navigation:** Entry: `UX-IA-006`, `UX-SCR-003`; Exit: `UX-NAV-006` (`Quotations`), `UX-NAV-007` (`Orders`).
4. **Responsive & platform:** `< 1280px` summary stacks below line grid (`WCAG 2.4.11` focus not obscured).
5. **Localization & accessibility:** `tabular-nums` + `dir="ltr"` on amounts (`NFR-003`); keyboard grid navigation.
6. **Validation & traceability:** `AC-008`, `AC-009`; `UX-VAL-001`, `UX-VAL-007`; Note: `GAP-004` (`PascalCase` response fields).

---

### `UX-SCR-005` (`SCR-005`) — Quotation Workspace (`Ready with conditions`: `GAP-014` scope limit)

- **Document control:** `UX-SCR-005` | `Draft` | `ACT-001` (`sales.create`), `ACT-002` (`sales.modify`) | Desktop Web | `UIR-009`, `UIR-010` | `UX-JNY-009` | `UX-NAV-006`.

1. **Purpose & outcome:** Create quotation (`>= 1` line, `ValidUntil >= IssueDate`) and confirm before expiry. Scope is limited to **Create / Confirm / List / Detail** only (`DR-002`); no edit/send/reject/cancel/convert.
2. **Content & hierarchy:** (1) Primary: Quotation header (`QuotationNumber`, `Status`, `IssueDate`, `ValidUntil`, `Total`) & lines; (2) Critical: `GAP-014` scope notice (`Send`/`Cancel`/`Convert`/`Edit` unavailable by product decision).
3. **Layout regions & density:** Header bar + `UX-CMP-008` notice + 2-col form/lines + sticky total (`Standard` density).
4. **Components & behavior:** `UX-CMP-004` (monetary), `UX-CMP-005` (`Draft`/`Confirmed`/`Expired`), `UX-CMP-008` (`GAP-014` scope notice), `UX-CMP-002` (`Create`, `Confirm`).
5. **Actions:** Primary: `Create Quotation` (`ACT-001`/`002`, `sales.create`), `Confirm Quotation` (`ACT-002`, `sales.modify`); Disabled/Omitted: `Send`, `Cancel`, `Convert to Order`, `Edit`, `Reject` (`GAP-014` / `DR-002`).
6. **Screen states:** `Draft`, `Loading`, `Confirmed`, `Expired Conflict (409 ErrQuotationExpired)`, `Validation Error (422)`, `Error (5xx)`.
7. **Navigation:** Entry: `UX-IA-008`; Exit: `UX-NAV-003`; Dirty-form leave guard.
8. **Responsive & platform:** `>= 1024px` 2-col; `< 1024px` stacked.
9. **Localization & accessibility:** Gregorian `YYYY-MM-DD`, `NFR-003` decimals, `ar`/`en` labels.
10. **Validation & traceability:** `AC-010`, `AC-011`; `UX-VAL-002`; Risks: `GAP-001`/`GAP-005` Closed; remaining `GAP-004` (contract casing note), `GAP-014` (out-of-scope actions by `DR-002`).

---

### `UX-SCR-006` (`SCR-006`) — Sales Order & Approval Workspace (`Conditional`: `GAP-001`, `GAP-005`, `GAP-007`, `GAP-010`, `GAP-011`)

- **Document control:** `UX-SCR-006` | `Draft` | `ACT-001` (`sales.create`), `ACT-002` (`sales.approve`/`modify`) | Desktop Web + Adaptive (Approvals) | `UIR-011`..`015`, `NFR-004` | `UX-JNY-003` | `UX-NAV-007`.

1. **Purpose & outcome:** Create sales order, review `DISCOUNT`/`CREDIT` approvals (SoD), confirm (locks snapshot), or cancel.
2. **Content & hierarchy:** (1) Primary: 4 status dimensions (`order_status`, `fulfillment_status`, `invoicing_status`, `payment_status`), `invoicing_policy`, `version`, `total`; (2) Supporting: `lines[]`, `approvals[]`; (3) Critical: SoD block explanation, `409 credit_blocked` banner, `GAP-001` UUID notice.
3. **Layout regions & density:** Status header strip + `Compact`/`Standard` lines table + Approvals panel + Sticky action/summary bar.
4. **Components & behavior:**

| Component ID | Role | Variant | Trigger | Preconditions | Result | Feedback/validation | Failure/recovery |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `UX-CMP-002` | Create / Confirm | Primary | Click action | `sales.create` / `sales.modify` | Calls `CreateOrder` / `ConfirmOrder` | Checks `order_status == "Pending"` (`GAP-007`) | Timeout: block auto-retry (`NFR-004`) |
| `UX-CMP-002` | Approve Order | Secondary | Click Approve | `Pending` & `UserID != requested_by` | Calls `ApproveOrder` | Disabled with SoD reason if same user | `403 segregation_of_duties` |
| `UX-CMP-007` | Cancel Confirm Modal | Danger | Click Cancel Order | `Not Started`/`Not Invoiced`/`Unpaid` | Calls `CancelOrder` | Warns cancellation is irreversible (`STA-008`) | `409` if execution started |

1. **Actions:** Primary: `Create Order` / `Confirm Order`; Secondary: `Approve Order` (`DISCOUNT`/`CREDIT`); Destructive: `Cancel Order` (modal); Disabled: `Approve` when SoD fails, `Cancel` once execution begins.
2. **Screen states:** `Draft`, `Pending` (approvals list), `Confirmed` (`SnapshotLocked`), `Cancelled` (terminal), `409 credit_blocked`, `403 SoD`, `409 version conflict` (reload prompt), `Timeout (NFR-004)`.
3. **Navigation:** Entry: `UX-IA-009`; Exit: `UX-NAV-008` (`Deliveries`), `UX-NAV-009` (`Invoices`); Dirty-form guard.
4. **Responsive & platform:** `< 1024px` stacks approvals & summary for manager mobile/tablet review.
5. **Localization & accessibility:** Text+icon badges (`WCAG 1.4.1`), `dir="ltr"` for `order_number`/amounts, `ar`/`en`.
6. **Validation & traceability:** `AC-012`..`016`; `UX-VAL-002`..`004`; Risks: `GAP-001`, `GAP-005`, `GAP-007`, `GAP-010`, `GAP-011`.

---

### `UX-SCR-007` (`SCR-007`) — Delivery Recording (`Ready`)

- **Document control:** `UX-SCR-007` | `Draft` | `ACT-002` (`sales.modify`) | Desktop Web | `UIR-016`, `NFR-004` | `UX-JNY-004` | `UX-NAV-008`.

1. **Purpose & outcome:** Record immutable partial or full delivery for a `Confirmed` order. Read-only delivery list/detail use `GET /api/v1/deliveries` and `GET /api/v1/deliveries/{id}` (`sales.read`). The contract and delivery view model have no delivery date field; do not display a delivery date.
2. **Content & hierarchy:** (1) Primary: Order reference (`order_id`) & line quantities (Ordered, Already Delivered, Remaining, Deliver Now); (2) Supporting: read-only delivery list/detail using contract fields only; (3) Critical: Immutability warning (`STA-009`).
3. **Layout regions & density:** Order lookup/context header + `Compact` lines grid + `UX-CMP-007` submit confirmation.
4. **Components & behavior:** `UX-CMP-003` (delivery lines), `UX-CMP-007` (immutable delivery modal).
5. **Actions:** Primary: `Record Delivery` (`sales.modify`); Disabled: If order is not `Confirmed` or `Deliver Now > Remaining`.
6. **Screen states:** `Form`, `Over-delivery Validation (422/409)`, `Recorded (Immutable)`, `Timeout (NFR-004)`.
7. **Navigation:** Entry: `UX-IA-010`, `UX-SCR-006`; Exit: `UX-NAV-007`, `UX-NAV-009`; Dirty-form guard.
8. **Responsive & platform:** `< 1024px` horizontal table scroll.
9. **Localization & accessibility:** `tabular-nums`, `ar`/`en`, modal focus trap.
10. **Validation & traceability:** `AC-017`; `UX-VAL-004`; `GAP-001`/`GAP-005` Closed. List/detail are read-only (`sales.read`); recording requires `sales.modify`.

---

### `UX-SCR-008` (`SCR-008`) — Invoicing & Adjustment Notes (`Conditional`: `GAP-001`, `GAP-005`)

- **Document control:** `UX-SCR-008` | `Draft` | `ACT-001` (`sales.create`), `ACT-002` (`sales.approve`/`modify`) | Desktop Web | `UIR-017`..`020`, `NFR-004` | `UX-JNY-005` | `UX-NAV-009`.

1. **Purpose & outcome:** Create draft invoice (`ORDERED`/`DELIVERED`), approve/post with SoD, monitor async `AccountingStatus`, and issue `CreditNote`/`DebitNote`.
2. **Content & hierarchy:** (1) Primary: `CommercialStatus` (`DRAFT`/`COMMERCIAL_POSTED`) + `AccountingStatus` (`PENDING`/`POSTED`/`PARTIALLY_POSTED`/`RECONCILIATION_REQUIRED`) + `total`; (2) Supporting: Lines & Adjustment Notes tab; (3) Critical: SoD check (`CreatedBy != auth.UserID`).
3. **Layout regions & density:** Status header + tabs (`Invoice` / `Credit & Debit Notes`) + sticky totals.
4. **Components & behavior:** `UX-CMP-005` (dual status badges), `UX-CMP-007` (immutable post modal), `UX-CMP-004` (note amounts).
5. **Actions:** Primary: `Create Draft` (`sales.create`), `Approve & Post` (`sales.approve` + SoD); Secondary: `Issue Credit Note` (capped at invoice total), `Issue Debit Note`; Disabled: `Approve & Post` if `CreatedBy == current_user`.
6. **Screen states:** `Draft`, `Posted (Immutable)`, `Accounting Pending/Reconciliation`, `403 SoD`, `Validation (422)`, `Timeout (NFR-004)`.
7. **Navigation:** Entry: `UX-IA-012`, `UX-SCR-006`; Exit: `UX-NAV-010`, `UX-NAV-011`.
8. **Responsive & platform:** `< 1024px` stacked tabs & horizontal table scroll.
9. **Localization & accessibility:** Separate `UX-TRM-003` labels (`مُرحّل تجاريًا` vs accounting), `NFR-003` decimals.
10. **Validation & traceability:** `AC-018`..`020`; `UX-VAL-003`, `UX-VAL-004`; Risks: `GAP-001`, `GAP-005`.

---

### `UX-SCR-009` (`SCR-009`) — Payments, Allocation & Refunds (`Ready with conditions`)

- **Document control:** `UX-SCR-009` | `Draft` | `sales.read` (list/detail), `ACT-002`/`ACT-004` (`sales.payment.record` for payment/advance/allocate), `ACT-002` (`sales.modify` for refund) | Desktop Web | `UIR-021`..`024`, `NFR-003` | `UX-JNY-006` | `UX-NAV-010`.

1. **Purpose & outcome:** Record positive `PAYMENT` or `ADVANCE`, issue `Refund` within refundable balance, and allocate payment balance to **posted** invoices; idempotency behavior is endpoint-specific as documented in OpenAPI.
2. **Content & hierarchy:** (1) Primary: Payment/Refund form (`amount`, `currency`, `payment_type`) and allocation workspace; (2) Supporting: payment header (`Amount`, `Currency`, `UnallocatedBalance`) and posted-invoice picker/list; (3) Critical: server-authoritative allocation note (no client-side `OpenBalance` field in invoice contract) and timeout/idempotency warning.
3. **Layout regions & density:** Tabs (`Record Payment/Advance` | `Allocate` | `Refund`) + allocation table/picker (`Standard` density).
4. **Components & behavior:** `UX-CMP-004` (`amount > 0`, currency/precision), `UX-CMP-002` (OpenAPI declares `Idempotency-Key` for payment/refund, not advance/allocation; independent client-generated allocation keys per `CHG-006`, without assuming server idempotency), `UX-CMP-003` (posted invoice selection), `UX-CMP-008` (server-authoritative allocation / timeout guidance).
5. **Actions:** Primary: `Record Payment` / `Record Advance` (`sales.payment.record`); Secondary: `Allocate Payment` (`sales.payment.record`, one invoice per API request; UI may batch selected invoices sequentially with independent idempotency keys and must stop on failure/uncertain outcome), `Issue Refund` (`sales.modify`).
6. **Screen states:** `Ready (Record/Refund/Allocate)`, `Submitting` (`aria-busy`), `Allocated (partial/complete)`, `Allocation Conflict/Validation (409/422; reload balances)`, `Exceeds Refundable Balance (422/409)`, `Recorded`, `Timeout (NFR-004; no blind auto-retry)`.
7. **Navigation:** Entry: `UX-IA-013`, `UX-SCR-008`; Exit: `UX-NAV-009`.
8. **Responsive & platform:** `< 1024px` stacked form and horizontally scrollable allocation table.
9. **Localization & accessibility:** `NFR-003` decimal strings, `dir="ltr"` amounts/IDs, `ar`/`en` labels.
10. **Validation & traceability:** `AC-021`, `AC-022`; `UX-VAL-004`, `UX-VAL-005`; Risks: `GAP-001`/`GAP-009`/`GAP-015` Closed; remaining risk is UX misuse of sequential allocation (mitigated by stop-on-error and server-authoritative balances).

---

### `UX-SCR-010` (`SCR-010`) — Sales Operations & Aging Reports (`Ready`)

- **Document control:** `UX-SCR-010` | `Draft` | `ACT-001`..`005` (`sales.read`) | Desktop Web + Adaptive | `UIR-025`..`027`, `UIR-033`, `NFR-005` | `UX-JNY-002` | `UX-NAV-002`.

1. **Purpose & outcome:** Monitor `Sales Summary`, `Fulfillment Backlog`, and `Commercial Aging` from async projections.
2. **Content & hierarchy:** (1) Primary: KPI strip + report table; (2) Supporting: Tab bar & tab-specific filters (`Sales Summary`: `from`..`to` `YYYY-MM-DD`; `Fulfillment Backlog`: no query params `routes.go:499`; `Commercial Aging`: `page`, `page_size <= 200` `routes.go:514`); (3) Critical: Persistent `NFR-005` async projection freshness banner and last successful client-fetch timestamp.
3. **Layout regions & density:** 3-tab bar + filter/refresh bar + `NFR-005` info banner + last-fetch status + `Compact` data table.
4. **Components & behavior:** `UX-CMP-003` (sortable/paginated aging table), `UX-CMP-008` (`NFR-005` freshness notice and localized last-fetch status), `UX-CMP-002` (`Manual Refresh`). Update the timestamp only after a successful report response; keep the prior timestamp after errors. The timestamp is client response completion time, not projection generation time.
5. **Actions:** Primary: `Apply Filters` / `Manual Refresh`; Secondary: Switch report tabs, paginate `Commercial Aging` (`<= 200`).
6. **Screen states:** `Loading`, `Empty` (no records in range), `Populated`, `Date Validation Error (from > to)`, `Error (5xx with correlation_id)`, `No successful report fetch yet`, and `Last successful fetch` (preserved during a failed refresh).
7. **Navigation:** Entry: `UX-IA-002` (default landing); Exit: `UX-NAV-004`, `UX-NAV-007`; Deep-linkable query params.
8. **Responsive & platform:** `>= 1024px` full KPIs + table; `< 1024px` stacked KPIs + horizontal table scroll.
9. **Localization & accessibility:** Gregorian `YYYY-MM-DD` (`Asia/Aden`), `NFR-003` `tabular-nums`, accessible HTML table alternative for any chart (`design.md` §7).
10. **Validation & traceability:** `AC-023`..`025`, `AC-028`; `UX-VAL-001`, `UX-VAL-006`, `UX-VAL-008`.

---

### `UX-SCR-011` (`SCR-011`) — Sales Returns Lifecycle (`Ready with conditions`)

- **Document control:** `UX-SCR-011` | `Draft` | `sales.read` (list/detail), `ACT-001` (`sales.create`), `ACT-002` (`sales.approve`/`modify`; reject uses `sales.approve`) | Desktop Web | `UIR-028`..`032` | `UX-JNY-007` | `UX-NAV-011`.

1. **Purpose & outcome:** Request return (linked to invoice/delivery), approve, inspect, complete (`Completed` auto-issues `CreditNote`), or reject (`Requested`/`Approved` only).
2. **Content & hierarchy:** (1) Primary: Return lifecycle stepper (`Requested` -> `Approved` -> `Inspected` -> `Completed`/`Rejected`) & lines; (2) Critical: reject is irreversible and the current API contract accepts **no request body** (no rejection reason field); auto-`CreditNote` confirmation on `Complete`.
3. **Layout regions & density:** Lifecycle stepper header + action area + return form/lines (`Standard` density).
4. **Components & behavior:** `UX-CMP-005` (lifecycle badges), `UX-CMP-007` (complete-return modal noting auto `CreditNote`; reject-return confirmation modal with no reason input).
5. **Actions:** Primary: `Request`, `Approve`, `Inspect`, `Complete`; Secondary/Destructive: `Reject Return` (`sales.approve`, `POST /api/v1/returns/{id}/reject`, no body) with confirmation modal.
6. **Screen states:** `Requested`, `Approved`, `Inspected`, `Completed` (auto `CreditNote`), `Rejected` (terminal), `403 Forbidden`, `409 Conflict` (already transitioned), `Timeout (NFR-004)`.
7. **Navigation:** Entry: `UX-IA-014`, `UX-SCR-008`; Exit: `UX-NAV-009` (`CreditNote`); Dirty-form guard.
8. **Responsive & platform:** `< 1024px` vertical stepper.
9. **Localization & accessibility:** Icon+text stepper (`WCAG 1.4.1`), focus trap/restore for confirmation modals, `ar`/`en`.
10. **Validation & traceability:** `AC-026`, `AC-027`; `UX-VAL-003`, `UX-VAL-004`; Risks: `GAP-001`/`GAP-005`/`GAP-008` Closed; rejection reason capture is not supported by current API contract (future CR only).

---

## 6. Post-`GAP-001` List, Filter, & Unblocked Dialog Specifications (`Ready` — Verified `P1`/`P3`)

> [!NOTE]
> Backend remediation (`P1`, `P3-01`..`P3-04`, and `P4-01`) is **verified complete** via [`docs/archive/ard/ARD-P4-01.md`](../archive/ard/ARD-P4-01.md) (مؤرشف) و[`docs/archive/ard/ARD-P4-02.md`](../archive/ard/ARD-P4-02.md) (مؤرشف). `GAP-001`, `GAP-002`, `GAP-005`, `GAP-008`, `GAP-009`, and `GAP-015` are **Closed**. Remaining unrelated gaps (`GAP-007`, `GAP-010`, `GAP-011`..`GAP-014`) remain tracked as conditions.
>
> **P3-03 reconciliation (2026-12-18):** this spec follows approved P2 decisions and current contracts: per `DR-001`, payment/advance/allocate use `sales.payment.record` and refund uses `sales.modify`; return reject uses `sales.approve` and the reject endpoint has no request body (no rejection reason). OpenAPI declares `Idempotency-Key` for payment and refund, but not for advance, allocation, or return reject. Per `CHG-006`, allocation remains server-authoritative (no invoice `open_balance` field), one invoice per request, and multi-invoice UI batches are sequential with independent client-generated keys and stop-on-failure/uncertainty; this UI behavior does not imply a server idempotency guarantee or contract change. Deliveries list/detail are read-only and use contract fields only; the contract/model has no delivery date field. Quotations scope remains Create/Confirm/List/Detail only (`DR-002`).

### 6.1 Standard Pagination & Search Contract (`UX-CMP-003` — `P3-01`)

Applies to the post-`GAP-001` list views (`UX-SCR-002`, `005`..`009`, `011`), with each endpoint's actual query support listed in §6.2:

- **Common query parameters:** `page` (integer `>= 1`, default `1`) and `page_size` (integer `1..200`, default `20` per `UX-DEC-008`). Send only endpoint-specific parameters declared in OpenAPI; `q`, `status`, and foreign-key filters are not universal.
- **Response envelope:** `{ items: [...], page, page_size, total }`.
- **Search behavior:** Debounce searches by `300ms`. Where the endpoint declares `q`, use server search. Otherwise search only the currently loaded page and label that scope in the UI; do not imply that a match elsewhere in the full dataset was ruled out.
- **Ordering:** OpenAPI declares no list sort parameter. Preserve API response order; do not imply server-side sorting or send an undocumented `sort` parameter.
- **Empty vs. No-Results states:**
  - `Empty`: the unfiltered server response has `total == 0`; show domain empty state + primary Create CTA (if authorized).
  - `No Results`: a server-supported filter produces no records, or the current-page-only search has no match. For local search, state explicitly that it covers the current page; offer **Reset Filters**.
- **Validation guard:** Client prevents `page < 1` or `page_size > 200`; if server returns `400 bad_request`, reset to `page=1, page_size=20` and surface inline warning.

### 6.2 Post-`GAP-001` List, Column, & Filter Matrix

| Screen ID | Target Endpoint (`P3`) | Table Columns (`UX-CMP-003`, RTL/LTR ordered) | Filters & Search (OpenAPI parameters / UI-only search) | Ordering | Primary Row Action | Current Status |
| --- | --- | --- | --- | --- | --- | --- |
| `UX-SCR-002` | `GET /api/v1/customers` | `CustomerCode` (`ltr`), `Name`, `DefaultCurrency`, `PaymentTermsDays`, `Status` (badge), `CreatedAt` (`YYYY-MM-DD`) | API: `q` (Name / `CustomerCode`), `status` (`Active`/`Suspended`/`Blocked`) | API response order; no sort parameter | Open profile / Start Order | `Ready` (`GAP-001` Closed) |
| `UX-SCR-005` | `GET /api/v1/quotations` | `QuotationNumber` (`ltr`), `Customer` (`customer_id`), `IssueDate`, `ValidUntil`, `Total` (`tabular-nums`), `Status` (badge) | API: `q` (`QuotationNumber`), `customer_id`, `status` (`Draft`/`Confirmed`/`Expired`) | API response order; no sort parameter | Open detail / Confirm | `Ready with conditions` (`GAP-014`) |
| `UX-SCR-006` | `GET /api/v1/orders` | `OrderNumber` (`ltr`), `Customer`, `OrderStatus`, `FulfillmentStatus`, `InvoicingStatus`, `PaymentStatus`, `Total` (`tabular-nums`), `CreatedAt` | API: `status`; order-number search is current-page-only. No `customer_id` or `q` parameter. | API response order; no sort parameter | Open workspace / Approve | `Ready with conditions` (`GAP-007`, `010`, `011`) |
| `UX-SCR-007` | `GET /api/v1/deliveries` | `DeliveryNumber` (`ltr`), `OrderID` (`ltr`), `LineCount`, `Status` | API: `order_id`; delivery-number search is current-page-only. | API response order; no sort parameter | Inspect immutable delivery | `Ready` (`GAP-001` Closed; `sales.read`) |
| `UX-SCR-007` | `GET /api/v1/deliveries/{id}` | Delivery ID, `OrderID`, `Status`, `Lines` | `id` (path) | N/A | Inspect immutable delivery | `Ready` (`sales.read`) |
| `UX-SCR-008` | `GET /api/v1/invoices` | `InvoiceNumber` (`ltr`), `OrderID` (`ltr`), `CommercialStatus` (badge), `AccountingStatus` (badge), `Total` (`tabular-nums`), `IssuedAt` | API: `status`; invoice-number search is current-page-only. No `q` or `order_id` parameter. | API response order; no sort parameter | Open invoice / Post / Issue Note | `Ready` (`GAP-001` Closed) |
| `UX-SCR-009` | `GET /api/v1/payments` | `PaymentRef` (`ltr`), `Customer`, `PaymentType` (`PAYMENT`/`ADVANCE`), `Amount` (`tabular-nums`), `UnallocatedBalance` (`tabular-nums`), `ReceivedAt` | API: `status`; payment-reference search is current-page-only. No `q`, `customer_id`, or type parameter. | API response order; no sort parameter | Allocate / Refund | `Ready` (`GAP-001`/`009`/`015` Closed) |
| `UX-SCR-011` | `GET /api/v1/returns` | `ReturnNumber` (`ltr`), `InvoiceID` (`ltr`), `Status` (`Requested`/`Approved`/`Inspected`/`Completed`/`Rejected`), `CreditNoteID` (`ltr`), `CreatedAt` | API: `status`; return-number search is current-page-only. No `q` or `invoice_id` parameter. | API response order; no sort parameter | Open lifecycle stepper | `Ready` (`GAP-001`/`008` Closed) |

### 6.3 Dialog Specifications (reconciled 2026-12-18, P3-03)

1. **`UX-SCR-009` — `AllocatePayment` Dialog / Tab (`Ready` — `GAP-009` Closed; contract-authoritative):**
   - **Preconditions:** Payment selected with `UnallocatedBalance > 0`; user holds `sales.payment.record` (`ACT-002`/`ACT-004`, per `DR-001` / final RBAC). Clean `AllocatePayment` contract accepts `invoice_id`, `amount`, and optional `allocation_id` only.
   - **Content:** Payment header (`Amount`, `Currency`, `UnallocatedBalance` in `UX-CMP-004` `tabular-nums`) + posted-invoice picker/list for the same customer (`InvoiceNumber`, `CommercialStatus == COMMERCIAL_POSTED`, `Total`/known invoice fields, `AllocateAmount` input). **No `OpenBalance` field is assumed** because the current invoice contract does not expose it.
   - **Validation & Safety:** For each allocation request enforce `AllocateAmount > 0`, `AllocateAmount <= current UnallocatedBalance` (UI guard), currency match, and `CurrencyPlaces` precision (`NFR-003`). The API allocates **one invoice per request**; per approved `CHG-006`, if the UI allows selecting multiple invoices, it submits **sequential** requests in user-confirmed order with a fresh client-generated idempotency key per request, refreshes balances after each success, and **stops on first failure or uncertain timeout** (no blind retry). The allocation OpenAPI operation does not declare an `Idempotency-Key` header, so this UI behavior is not a claim of server-side idempotency. Server validation is authoritative for posted/ownership/balance.
   - **States:** `Idle`, `Validating` (client guards), `Submitting` (`aria-busy`), `Allocated` (partial/complete; balances refreshed), `Blocked` (no unallocated balance / no posted invoices), `409/422` (server-authoritative rejection; reload balances), `Timeout` (uncertain; require refresh before next action).

2. **`UX-SCR-011` — `RejectReturn` Confirmation Modal (`UX-CMP-007` — `Ready` — `GAP-008` Closed; contract-authoritative):**
   - **Preconditions:** Return status is `Requested` or `Approved` (not `Completed`/`Rejected`); user holds `sales.approve` (final RBAC / P1-02 alignment).
   - **Content:** Irreversible action warning (`Danger` variant), `ReturnNumber` (`dir="ltr"`), and explicit note: **rejection reason is not captured** because `POST /api/v1/returns/{id}/reject` accepts no request body in the current contract. (A reason field is a future contract/change-request item, not an MVP/UI assumption.)
   - **Actions:** `Confirm Reject` (`Danger`, calls `POST /api/v1/returns/{id}/reject` with no body; OpenAPI declares no `Idempotency-Key` header for this operation) and `Cancel` (restores focus to trigger button).
   - **States:** `Confirming`, `Submitting` (locks button), `Rejected` (terminal badge; disables `Approve`/`Inspect`/`Complete`/`Reject`), `403 Forbidden`, `409 Conflict` (status already transitioned).
