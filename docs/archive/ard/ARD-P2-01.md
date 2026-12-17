# ARD-P2-01 - Frontend Application Architecture

- **Phase/task:** P2 / P2-01
- **Status:** Approved
- **Date:** 2026-12-17

## Decision

Adopt `flutter_bloc/Cubit` for business feature application state,
`ChangeNotifier` only for shared app UI preferences, `GetIt` for dependency
registration, repositories for backend access, and pure mappers for API/UI
view-model conversion.

## Architecture

- Documented the layer chain:
  `UI -> Application -> Repositories -> SalesClient -> NetworkAPI -> sales_backend`.
- Mapped all ten business screens to their repositories and primary use cases.
- Included AuthRepository and ObservabilityRepository as shared infrastructure.
- Defined `Initial`, `Loading`, `Refreshing`, `Loaded/Success`, `Empty`,
  `Submitting`, and `Failure/Error`.
- Defined `PagedState`, `CommandState`, stale-data handling, 409 conflict
  handling, server-authoritative refresh, and double-submit prevention.
- Prohibited `double` financial values and direct API access from UI.
- Defined GetIt singleton/factory lifetimes and `GlobalErrorController`,
  `ApiError`, session, RBAC, and SoD boundaries.

## Verification

- [Frontend Application Architecture](../architecture/frontend_application_architecture.md)
  exists and covers all ten modules and all twelve repositories.
- The document covers error contracts, 409 conflicts, stale state, concurrency,
  decimal money, refresh policy, and layer dependencies.
- No `lib/` code was changed because P2-01 is documentation-only.

## Acceptance checklist

- [x] The architecture document exists and is marked approved.
- [x] The Flutter state pattern is defined: `Cubit` for business features and
  `ChangeNotifier` only for shared app UI state.
- [x] All ten business screens are mapped to repositories and use cases.
- [x] Standard read and command states, pagination, and error contracts are
  documented.
- [x] `409`, stale data, refresh policy, and double-submit handling are defined.
- [x] Layer boundaries, GetIt lifetimes, session, RBAC, SoD, and decimal-money
  rules are documented.
- [x] P1 is recorded as complete and all P1 tasks have approval evidence.
