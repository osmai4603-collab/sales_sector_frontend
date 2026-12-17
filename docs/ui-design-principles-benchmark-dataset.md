# مجموعة الاختبار المرجعية المستقلة (`Benchmark Dataset` — `ui-design-principles-auditor`)

> **الغرض:** ملف مستقل وقابل لإعادة الاستخدام لتوثيق حالات الاختبار المرجعية (`Ground Truth`) خارج حزمة المهارة الأساسية، لتمكين مقارنة أداء الإصدارات المتعاقبة (`v2.2.0`, `v2.6.0+`) على الحالات نفسها بموضوعية.

---

## 1. سجل حالات الاختبار المرجعية (`RUN-001` Pilot + حالات `RUN-002/003`)

| Test Case ID | Platform | Direction | Defect Category | Expected Result | Evidence Reference | Ground Truth Decision | Independent Reviewer | Adjudication Date |
| :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- |
| **`TC-001`** | Flutter Native | `RTL (ar)` | Design Tokens (Spacing) | `Defect (TP)` — `UID-001` | `session_expired_modal.dart:20,22,31,37` + 5 screens vs `SalesSpacing` | `Confirmed Defect` | *Pending Independent Review* | `2026-12-17` |
| **`TC-002`** | Flutter Native | `RTL (ar)` | Typography (`TextTheme`) | `Defect (TP)` — `UID-002` | `sales_summary_tab.dart:107`, `commercial_aging_tab.dart:83` vs `sales_core_theme.dart:135` | `Confirmed Defect` | *Pending Independent Review* | `2026-12-17` |
| **`TC-003`** | Flutter Native | `RTL (ar)` | Internal Consistency | `Pending` — `UID-003` | `sales_summary_tab.dart:102-109` vs `SalesStatusTone` | `Unresolved / Pending Adjudication` | *Pending Independent Review* | `2026-12-17` |
| **`TC-004`** | Flutter Native | `LTR (en)` | Target Size (`2.5.8`) | `Pending` — `UID-004` | `app_top_utility_bar.dart:94-103` (`CircleAvatar radius: 18`) | `Unresolved / Pending Adjudication` | *Pending Independent Review* | `2026-12-17` |
| **`TC-005`** | Flutter Native | `LTR (en)` | Design Tokens (Overlay) | `Defect (TP)` — `UID-005` | `customers_screen.dart:641` vs `session_expired_modal.dart:15` | `Confirmed Defect` | *Pending Independent Review* | `2026-12-17` |
| **`TC-006`** | Flutter Native | `RTL (ar)` | RTL/LTR Adaptability | `Clean (TN)` | `grep` across `lib/ui/` & `lib/core/widgets/` (`0` hardcoded `left/right`) | `Confirmed Clean (TN)` | *Pending Independent Review* | `2026-12-17` |
| **`TC-007`** | Flutter Native | `RTL (ar)` | Design Tokens (Radius) | `Clean (TN)` | `BorderRadius` uses `tokens.radii.medium` | `Confirmed Clean (TN)` | *Pending Independent Review* | `2026-12-17` |
| **`TC-008`** | Flutter Native | `LTR (en)` | Typography (`Numeric`) | `Clean (TN)` | `pricing_summary_card.dart:101` + `sales_numeric_text.dart:30-38` | `Confirmed Clean (TN)` | *Pending Independent Review* | `2026-12-17` |
| **`TC-009`** | Flutter Web / Web | `RTL` & `LTR` | Reflow & Focus (`1.4.10`, `2.4.11`) | `RUN-002` | `320 CSS px` / `256 CSS px` + `Keyboard Focus` | `Pending Execution` | — | — |
| **`TC-010`** | Flutter Native (`Android`/`iOS`) | `RTL` & `LTR` | Visual Hierarchy / Affordance / States | `RUN-003` | `E3` Runtime + `Accessibility Guideline API` | `Pending Execution` | — | — |
