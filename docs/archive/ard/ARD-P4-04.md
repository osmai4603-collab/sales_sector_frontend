# ARD-P4-04 — RTL/LTR and Accessibility Verification

- **Phase/task:** P4 / P4-04
- **Status:** Approved
- **Date:** 2026-12-17

## Decision and implementation

Added `test/ui/a11y_rtl_integration_test.dart` to verify the P4 RTL/LTR and accessibility requirements:

- Arabic and English locale direction in the integrated application shell.
- Light and dark theme selection remains available across locale changes.
- Numeric and monetary content keeps LTR isolation under an RTL directionality context.
- `SalesNoticeBanner` exposes an accessible live-region label.
- Shared action controls support keyboard activation and focus.
- Shared light/dark status and text token pairs meet the WCAG AA contrast thresholds used by P4-04.

No runtime code change was required for this task because the existing shared widgets and theme integration already provide the tested behavior.

## Verification

- `flutter test test/ui/a11y_rtl_integration_test.dart`: 5 tests passed.
- `flutter analyze test/ui/a11y_rtl_integration_test.dart lib/core/widgets/sales_notice_banner.dart lib/core/widgets/sales_action_button.dart`: no issues found.

## Acceptance

- RTL/LTR and theme tests pass.
- No critical or high accessibility violations are documented in the P4-04 automated evidence.

## Approval

- **Decision:** Approved for P4 verification readiness.
- **Evidence:** 5 P4-04 tests passed; targeted Flutter analysis reported no issues.
- **Approved by:** Copilot
- **Approval date:** 2026-12-17
