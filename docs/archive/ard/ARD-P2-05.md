# ARD-P2-05 - Legacy Structure Cleanup

- **Phase/task:** P2 / P2-05
- **Status:** Approved
- **Date:** 2026-12-17

## Decision

Remove the empty legacy `lib/logic/` and `lib/data/` directory trees. Keep
`lib/application/` as the application-state and feature-controller layer and
`lib/repositories/` as the repository layer.

## Verification

- Confirmed that `lib/logic/providers/`, `lib/logic/services/`,
  `lib/data/models/`, and `lib/data/repositories/` contained no files.
- Removed the empty directories and their now-empty parents.
- Confirmed that `lib/` has no remaining `logic/` or `data/` directories.
- Confirmed that Dart sources and tests contain no imports or references to
  `lib/logic/` or `lib/data/`.
- The architecture document continues to prohibit the legacy structure:
  [frontend_application_architecture.md](../architecture/frontend_application_architecture.md).
- A complete test discovery run through the VS Code Flutter test runner reported
  125 passing tests and 13 failing tests. The failures are in existing UI and
  application-core behavior tests; no failure references `lib/logic/` or
  `lib/data/`, and none indicates that the directory cleanup broke an import.
- The standalone `flutter analyze` and `flutter test` commands could not be
  invoked because no Flutter executable is available in `PATH` or in a known
  local SDK location.

## Acceptance checklist

- [x] `lib/` is free of conflicting legacy `logic/` and `data/` directories.
- [x] No Dart file or test imports or references the removed structure.
- [x] The approved architecture remains the source of truth for
  `lib/application/` and `lib/repositories/`.
