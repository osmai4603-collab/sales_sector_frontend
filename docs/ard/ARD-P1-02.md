# ARD-P1-02 — Shared App Shell

- **Phase/task:** P1 / P1-02
- **Status:** Verified
- **Date:** 2026-12-11

## Decision

Keep navigation, tenant/company context, locale/theme controls, and protected screen content in the shared `AppShell`.

## Implementation and verification

`lib/ui/layouts/app_shell.dart` coordinates `AppSidebar` and `AppTopUtilityBar`; `NavigationItems` defines the permission-filtered route list. `test/navigation_shell_test.dart` verifies expanded, icon-rail, and drawer layouts and all menu destinations. The final full suite passes; see [ARD-P5-01](ARD-P5-01.md).
