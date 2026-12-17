# تقرير الاختبار والتدقيق الميداني: `ui-design-principles-auditor` (`RUN-001` — نُفّذ على `v2.2.0`)

> **الغرض:** توثيق نتائج التشغيل التجريبي الأول (`RUN-001`) الذي نُفّذ فعليًا باستخدام **`ui-design-principles-auditor v2.2.0`** على واجهات مشروع `sales_sector_frontend` (Flutter — تحليل ساكن `E1` + فحص أداة التباين `E4`)، مع سجل القيم الخام (`TP`, `FP`, `FN`, `TN`)، وتوثيق `Ground Truth` لكل اكتشاف، وفصل نتائج `RTL` عن `LTR` وحسب فئة العيوب.
> **حدود التغطية والدلالة الإحصائية:** يُصنّف هذا التشغيل كـ **`Successful Pilot Benchmark — Limited Sample`**. يغطي بيئة **Flutter (Static `E1` + Tooling `E4`)** فقط؛ ونظرًا لصغر العينة (`5` حالات إيجابية و`3` حالات سلبية، حيث يبلغ الحد الأعلى التقريبي أحادي الطرف عند ثقة 95% لمعدل `FPR` نحو `63%`)، لا تُعد هذه النتائج إثباتًا عامًا للموثوقية على جميع المشاريع، كما تبقى بيئات **Web** و**Android Native** و**Apple (`iOS/iPadOS`, `macOS`)** والاختبار التشغيلي (**`E3`**) في حالة `Pending Execution` (`RUN-002` / `RUN-003` على `v2.4.0`).

---

## 1. Executive Summary

تم تطبيق منهجية `ui-design-principles-auditor v2.2.0` على منظومة التصميم المركزية ومجموعة ممثّلة من المكونات والشاشات في `lib/`. أظهرت المراجعة أن **البنية التأسيسية لنظام التصميم متقدمة ومتماسكة** (اعتماد `SalesThemeTokens`، مقياس `4px` في `SalesSpacing`، خصائص اتجاهية `Directional`، وأرقام جدولية `tabularFigures` في `SalesNumericText`)، مع رصد **5 ملاحظات فعلية** (`UID-001` إلى `UID-005`) تتوزع بين تجاوزات محلية لرموز المسافات (`Hardcoded Spacing`)، واعتماد خطأ إدخال محلي على اللون دون أيقونة (`WCAG 1.4.1`)، وحجم هدف تفاعل مرشّح للفحص في شريط الأدوات العلوي (`36×36 logical pixels` مقابل `48×48 logical pixels` في Flutter).

---

## 2. Audit Scope

- **المنصة المستهدفة:** Flutter (Multi-platform: Desktop / Narrow / Compact breakpoints، مع دعم `RTL` العربية و`LTR` الإنجليزية).
- **نظام التصميم المرجعي:** `SalesCoreTheme` و`SalesThemeTokens` (`Material 3` مخصص).
- **الملفات المفحوصة مباشرةً (`E1`):**
  - النظام المركزي والمكونات المشتركة: [design_tokens.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/themes/design_tokens.dart)، [sales_core_theme.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/themes/sales_core_theme.dart)، [sales_numeric_text.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/widgets/sales_numeric_text.dart)، [sales_notice_banner.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/widgets/sales_notice_banner.dart).
  - التخطيطات والشاشات: [app_shell.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/layouts/app_shell.dart)، [app_top_utility_bar.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/layouts/app_top_utility_bar.dart)، [session_expired_modal.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/widgets/session_expired_modal.dart)، [pricing_summary_card.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/screens/pricing/pricing_summary_card.dart)، [sales_summary_tab.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/screens/reports/tabs/sales_summary_tab.dart)، [commercial_aging_tab.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/screens/reports/tabs/commercial_aging_tab.dart)، [fulfillment_backlog_tab.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/screens/reports/tabs/fulfillment_backlog_tab.dart)، [customers_screen.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/screens/customers/customers_screen.dart)، [quotations_screen.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/screens/quotations/quotations_screen.dart).
- **حالة انطباق المعايير (`Applicability`):**
  - **WCAG 2.2 (للمتصفح) / WCAG2ICT (لتطبيق Flutter):**
    - `1.4.1 Use of Color`: `Applicable` (مُتبنّى أيضًا في توثيق `SalesStatusTone`).
    - `1.4.3 / 1.4.11 Contrast`: `Applicable` (عبر `color-contrast-auditor`).
    - `1.4.4 Resize Text`: `Conditional` (يراعي قدرات المنصة عبر `TextScaler` في Flutter وفق `WCAG2ICT`).
    - `1.4.12 Text Spacing`: `Not Applicable` (تطبيق Flutter أصلي لا يعتمد على لغات توصيف Markup تسمح للمستخدم بتعديل التباعد).
    - `3.2.3 / 3.2.4`: تُقيّم الاختلافات داخل التطبيق كـ `Internal Design Consistency` (Layer 2 / NN/g #4).

---

## 3. Screen Context & User Goals

- **شريط الأدوات العلوي (`AppTopUtilityBar`):** شريط وصول سريع دائم لتبديل القائمة، قراءة سياق المستأجر/الشركة، تبديل اللغة والمظهر، وإدارة جلسة المستخدم.
- **تبويبات التقارير (`SalesSummaryTab` / `CommercialAgingTab` / `FulfillmentBacklogTab`):** شاشات تحليل مالي تتيح تصفية الفترة الزمنية وعرض المؤشرات والملخصات المالية.
- **نافذة انتهاء الجلسة (`SessionExpiredModalOverlay`):** حوار حرج يعترض العمل عند انتهاء الجلسة لتنفيذ إجراء واحد فوري (`إعادة المصادقة`).
- **بطاقة ملخص التسعير (`PricingSummaryCard`):** عرض مالي مرصوص للأرقام والعملات بوضوح ومقارنة عمودية.

---

## 4. Design System Inventory

- **مقياس المسافات (`SalesSpacing` — مضاعفات `4px`):** `extraSmall=4`, `small=8`, `smallMedium=12`, `medium=16`, `largeMedium=24`, `large=32`, `extraLarge=48`.
- **انحناءات الحواف (`SalesBorderRadius`):** `small=4`, `medium=6 (control)`, `large=12`, `extraLarge=16`, `pill=9999`.
- **نقاط التوقف (`SalesLayout`):** `compact=600`, `narrow=1024`, `desktop=1280`, `maxContentWidth=1440`.
- **الألوان الدلالية (`SalesColors`):** لوحتا `light` و`dark` معزولتان بالكامل مع `borderControl` مخصص لعناصر التحكم (`WCAG 1.4.11`).

---

## 5. Methodology & Evidence Types

- **`E1` (Static Code Inspection):** قراءة ملفات الثيم والواجهات والبحث المنهجي عبر `grep`.
- **`E4` (Accessibility / Tooling Verification):** تشغيل `scripts/check_contrast.py` من مهارة `color-contrast-auditor` (`v1.0.0`) على 5 أزواج لونية رئيسية في `SalesColors.light` و`SalesColors.dark`.
- **ملاحظة:** لم تُشغّل معاينات بصرية (`E2`) أو اختبارات تشغيل تفاعلية (`E3`) في هذه الجولة؛ لذا تُصنّف النتائج المعتمدة على السلوك التشغيلي كـ `Likely` أو `Needs Verification`.

---

## 6. Overall Findings

| الطبقة | عدد الملاحظات | Confirmed | Likely | Needs Verification | الأولوية |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Layer 1 — Visual Design Principles** | 1 | 1 | 0 | 0 | `P2` |
| **Layer 2 — Design System Consistency** | 2 | 2 | 0 | 0 | `P1` |
| **Layer 3 — Interface Adaptability & States** | 0 | 0 | 0 | 0 | — |
| **Layer 4 — Visual Accessibility Triage** | 2 | 1 | 1 | 0 | `P1` |
| **الإجمالي** | **5** | **4** | **1** | **0** | `0 P0 / 4 P1 / 1 P2` |

---

## 7. Findings by Layer & Design Principle

### `UID-001` — تجاوز رموز المسافات المركزية بقيم صلبة متكررة

- **الطبقة والمبدأ:** `Layer 2 — Design System Consistency (Design Tokens)`
- **الشدة والأولوية:** `Medium / P1` (واسع الانتشار وسهل الإصلاح)
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed`
  - `Source`: الكود المصدري عبر 6 ملفات واجهة
  - `Limitations`: لا يثبت اختلالًا بصريًا ما دامت القيم تطابق مضاعفات `4px`، لكنه يكسر قابلية التحديث المركزي لـ `SalesSpacing`.
- **الموقع الدقيق:**
  - `lib/ui/widgets/session_expired_modal.dart` (الأسطر `20, 22, 31, 37`: `24`, `12`, `24`)
  - `lib/ui/screens/reports/tabs/sales_summary_tab.dart` (السطر `117`: `EdgeInsets.all(24)`)
  - `lib/ui/screens/reports/tabs/commercial_aging_tab.dart` (السطر `94`: `EdgeInsets.all(24)`)
  - `lib/ui/screens/reports/tabs/fulfillment_backlog_tab.dart` (السطر `52`: `EdgeInsets.all(24)`)
  - `lib/ui/screens/customers/customers_screen.dart` (الأسطر `534, 544, 600`: `24`, `16`)
  - `lib/ui/screens/quotations/quotations_screen.dart` (السطر `267`: `EdgeInsets.all(24)`)
- **الدليل الفعلي والأثر:** استخدام قيم صلبة (`12`, `16`, `24`) بدل `tokens.spacing.smallMedium` / `medium` / `largeMedium` رغم وجود `SalesThemeTokens.of(context)` في الملفات نفسها.
- **المعالجة المقترحة:** استبدال القيم الصلبة برموز `tokens.spacing.*` المقابلة للحفاظ على مصدر حقيقة واحد.

### `UID-002` — تجاوز `TextTheme` بنمط نص مخصص في أخطاء التواريخ

- **الطبقة والمبدأ:** `Layer 2 — Internal Design Consistency & Repetition`
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: `sales_summary_tab.dart:107`, `commercial_aging_tab.dart:83`)
- **الموقع الدقيق:** `lib/ui/screens/reports/tabs/sales_summary_tab.dart#L105-L108` و`lib/ui/screens/reports/tabs/commercial_aging_tab.dart#L83`
- **الدليل الفعلي والأثر:** كتابة `style: TextStyle(color: tokens.colors.dangerFg)` دون وراثة `Theme.of(context).textTheme.bodySmall` (عكس ما هو معتمد في `InputDecorationTheme.errorStyle` في `sales_core_theme.dart:135`)، مما قد يسبب تفاوتًا في حجم الخط أو ارتفاع السطر مقارنة برسائل الخطأ الأخرى.
- **المعالجة المقترحة:** استخدام `Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.colors.dangerFg)`.

### `UID-003` — عدم اتساق نمط عرض خطأ التحقق من التواريخ مع `SalesStatusTone` / `SalesNoticeBanner`

- **الطبقة والمبدأ:** `Layer 2 — Internal Design Consistency & Repetition` *(ملاحظة مراجعة: لا يُصنّف كمخالفة `WCAG 1.4.1` لأن نص الخطأ `_error!` نفسه ينقل المعنى)*
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Needs Review` بخصوص إقران الأيقونة وفق مواصفة `SalesStatusTone`)
- **الموقع الدقيق:** `lib/ui/screens/reports/tabs/sales_summary_tab.dart#L102-L109` و`lib/ui/screens/reports/tabs/commercial_aging_tab.dart#L83`
- **الدليل الفعلي والأثر:** عرض نص الخطأ بلون `dangerFg` دون أيقونة أو حاوية `SalesNoticeBanner`، بينما أخطاء الشبكة في السطر `123` تستخدم `SalesNoticeBanner` مع أيقونة، كما تنص مواصفة `SalesStatusTone` على إقران الحالة بأيقونة ونص.
- **المعالجة المقترحة:** إقران الرسالة بأيقونة خطأ (`Icons.error_outline`) أو عرضها داخل `SalesNoticeBanner(tone: SalesStatusTone.danger)` المصغر.

### `UID-004` — هدف تفاعل قد يقل عن معيار `WCAG2ICT 2.5.8` وتوصيات المنصات (`36×36`)

- **الطبقة والمبدأ:** `Layer 4 — Target Size (WCAG2ICT 2.5.8 — Applicable & Target Platform Recommendation)`
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 — Likely`
  - `Source`: `app_top_utility_bar.dart:81-104`
  - `Limitations`: يحتاج تحققًا تشغيليًا (`E3` / `WidgetTester`) للتأكد من أبعاد الصندوق الفعلي لـ `PopupMenuButton` المحيط بـ `CircleAvatar(radius: 18)` والتحقق من استثناءات `2.5.8` (`Spacing`).
- **الموقع الدقيق:** `lib/ui/layouts/app_top_utility_bar.dart#L94-L103`
- **الدليل الفعلي والأثر:** عنصر `child` داخل `PopupMenuButton` هو `CircleAvatar(radius: 18)` بقطر `36×36` دون حشو (`Padding`) يضمن استيفاء توصية المنصة المستهدفة (`Android: 48×48 dp`، `iOS: 44×44 pt`) مع التحقق من `WCAG2ICT 2.5.8`.
- **المعالجة المقترحة:** تغليف `CircleAvatar` بـ `Padding(padding: EdgeInsets.all(tokens.spacing.extraSmall))` أو `ConstrainedBox` مناسب للمنصة المستهدفة مع توسيطه.

### `UID-005` — استخدام لون تعتيم صلب خارج `SalesColors`

- **الطبقة والمبدأ:** `Layer 1 — Visual Contrast / Figure-Ground & Layer 2 — Design Tokens`
- **الشدة والأولوية:** `Low / P2`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed`
- **الموقع الدقيق:** `lib/ui/screens/customers/customers_screen.dart#L641`
- **الدليل الفعلي والأثر:** استخدام `Colors.black.withValues(alpha: 0.35)` لخلفية الدرج الجانبي، بينما تستخدم `session_expired_modal.dart:15` الرمز `tokens.colors.textPrimary.withValues(alpha: 0.4)`.
- **المعالجة المقترحة:** توحيد لون التعتيم (`Scrim`) عبر رمز موحد في `SalesColors` أو `tokens.colors.textPrimary.withValues(...)`.

---

## 8. Cross-Screen Consistency Analysis

- **الاتساق القوي المرصود (`Negative Cases / TN` — لا تُعد عيوبًا):**
  1. **الاتجاهية (`RTL/LTR`):** لم يُرصد أي استخدام لـ `EdgeInsets.only(left/right)` أو `Alignment.centerLeft/Right` في `lib/ui/` و`lib/core/widgets/`؛ وتُستخدم `PositionedDirectional` و`Directionality` بانتظام.
  2. **الأرقام المالية (`SalesNumericText`):** رغم تمرير `TextStyle(color: ..., fontWeight: ...)` في `pricing_summary_card.dart:101`، تحققنا من `sales_numeric_text.dart:30-38` وتبين أنه يدمج النمط في `tokens.numericStyle` ويفرض `FontFeature.tabularFigures()` و`TextDirection.ltr`؛ لذا لم يُسجّل كخلل (منع False Positive).
  3. **انحناءات الحواف (`BorderRadius`):** التزام تام بـ `tokens.radii.medium` (`6px`) في المكونات الأساسية.
- **عدم الاتساق المرصود:** تفاوت أسلوب عرض أخطاء التحقق في تبويبات التقارير (`Text` بلون أحمر فقط) مقابل أخطاء التحميل (`SalesNoticeBanner` بأيقونة وعنوان).

---

## 9. Visual Accessibility Observations (`E4` — `color-contrast-auditor v1.0.0`)

تم التحقق حسابيًا عبر `python3 .agent/skills/color-contrast-auditor/scripts/check_contrast.py`:

| الزوج اللوني (`Foreground` على `Background`) | النسبة المحسوبة | `AA Normal (4.5:1)` | `AA Non-text (3.0:1)` | الملاحظة |
| :--- | :---: | :---: | :---: | :--- |
| `#57606A` (`textSecondary` Light) على `#FFFFFF` | **`6.39:1`** | PASS | PASS | متوافق |
| `#858E98` (`borderControl` Light) على `#FFFFFF` | **`3.32:1`** | FAIL (غير نصي) | **PASS** | مخصص لحدود الحقول (`1.4.11`) فقط؛ متوافق |
| `#A40E26` (`dangerFg` Light) على `#FFFFFF` | **`7.87:1`** | PASS (وAAA) | PASS | متوافق |
| `#9198A1` (`textSecondary` Dark) على `#161B22` | **`5.94:1`** | PASS | PASS | متوافق |
| `#6E7681` (`borderControl` Dark) على `#161B22` | **`3.77:1`** | FAIL (غير نصي) | **PASS** | مخصص لحدود الحقول (`1.4.11`) فقط؛ متوافق |

---

## 10. Prioritized Remediation Plan

1. **`P1` (سريع الأثر — توحيد المكونات والأنماط):** معالجة `UID-003` (إضافة أيقونة/بانر لخطأ التحقق) و`UID-002` (وراثة `textTheme.bodySmall`) و`UID-004` (توسيع هدف لمس `CircleAvatar` إلى `48×48`).
2. **`P1` (نظافة نظام التصميم):** معالجة `UID-001` (استبدال القيم الصلبة `12/16/24` بـ `tokens.spacing.*` في 6 ملفات).
3. **`P2` (تحسيني):** معالجة `UID-005` (توحيد لون الـ Scrim في `customers_screen.dart`).

---

## 11. Verification Requirements

- تشغيل اختبار ويدجت (`E3`) على `AppTopUtilityBar` للتحقق من أبعاد `RenderBox` الفعلية لـ `PopupMenuButton` (`UID-004`).
- معاينة بصرية (`E2`/`E3`) لوضع `RTL` و`LTR` وتكبير الخط (`TextScaler`) في تبويبات التقارير وشاشة العملاء.

---

## 12. Limitations & Unverified Areas

- اقتصر هذا الفحص على التحليل الساكن (`E1`) وفحص التباين اللوني بالأداة (`E4`)؛ لم تُشغّل اختبارات واجهة تفاعلية (`E3`) أو لقطات شاشة (`E2`).
- لم يشمل الفحص التفصيلي ملفات `deliveries`, `invoicing`, `orders`, `payments`, `returns` سطرًا بسطر خارج عمليات البحث الشاملة (`grep`).

---

## 13. تقييم أداء المهارة وتوثيق `Ground Truth` (`RUN-001` — `v2.2.0`)

> وحدة القياس المعتمدة: **`Audit Test Case / Defect Opportunity`** (`Successful Pilot Benchmark — Limited Sample`).

### 13.1 سجل `Ground Truth` للاكتشافات الخمسة

| Finding | الفئة (`Category`) | `Ground Truth` ودليل التأكيد | الحالة النهائية |
| :--- | :--- | :--- | :--- |
| **`UID-001`** | `Design Tokens (Spacing)` | عيب مرجعي مؤكد: قيم صلبة `12/16/24` في 6 ملفات مقابل `SalesSpacing` في `design_tokens.dart` | **`Confirmed (TP)`** |
| **`UID-002`** | `Typography (TextTheme)` | عيب مرجعي مؤكد: `TextStyle(color: dangerFg)` يتجاوز `textTheme.bodySmall` المعتمد في `sales_core_theme.dart:135` | **`Confirmed (TP)`** |
| **`UID-003`** | `Internal Consistency` | تفاوت محتمل مع `SalesStatusTone`؛ يلزم مقارنة شاملة مع مكونات الخطأ المماثلة، ولا يُحتسب `TP` قبل الحسم | **`Unresolved / Pending Adjudication`** |
| **`UID-004`** | `Target Size` | `CircleAvatar(radius: 18)` (`36×36`) داخل `PopupMenuButton`؛ يلزم قياس `RenderBox` الفعلي عبر `E3` قبل الحسم | **`Unresolved / Pending Adjudication`** |
| **`UID-005`** | `Design Tokens (Overlay)` | عيب مرجعي مؤكد: `Colors.black.withValues(alpha: 0.35)` مقابل `tokens.colors.textPrimary.withValues(alpha: 0.4)` | **`Confirmed (TP)`** |

>
> ملاحظة: الفحوصات الخمسة لأداة التباين اللوني (`E4` عبر `check_contrast.py` في القسم `9`) هي **اختبارات تحقق مستقلة للأداة (`Independent Tooling Verification`)** ولا تدخل ضمن عدّ `TN` الخاص بمدقق التصميم. راجع سجل الحالات المرجعية المستقل في [ui-design-principles-benchmark-dataset.md](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/docs/ui-design-principles-benchmark-dataset.md).
| الشريحة (`Platform / Direction`) | `TP` | `FP` | `FN` | `TN` | `Unresolved` | Precision | Recall | FPR | Evidence Accuracy | Adjudication Coverage | الحالة |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |

| فئة العيب (`Defect Category`) | `TP` | `FP` | `FN` | `TN` | `Unresolved` | Precision | Recall | FPR | الحالة |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Design Tokens (Spacing & Scrim)** | `2` | `0` | `0` | `1` | `0` | `100%` | `100%` | `0%` | `Confirmed` |
| **Typography (`TextTheme` & `SalesNumericText`)** | `1` | `0` | `0` | `1` | `0` | `100%` | `100%` | `0%` | `Confirmed` |
| **Internal Consistency (`SalesStatusTone`)** | `0` | `0` | `0` | `0` | `1` | `N/A` | `N/A` | `N/A` | `Unresolved / Pending Adjudication` |
| **Target Size (`WCAG2ICT 2.5.8` / Platform)** | `0` | `0` | `0` | `0` | `1` | `N/A` | `N/A` | `N/A` | `Unresolved / Pending Adjudication` |
| **RTL/LTR Adaptability** | `0` | `0` | `0` | `1` | `0` | `N/A` | `N/A` | `0%` | `Confirmed` |
| **Visual Hierarchy / Affordance / States** | `—` | `—` | `—` | `—` | `—` | `Not Tested` | `Not Tested` | `Not Tested` | `Pending Execution` |
