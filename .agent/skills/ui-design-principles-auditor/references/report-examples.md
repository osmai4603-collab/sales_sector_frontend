# النماذج المرجعية للتقارير (`Golden Report Examples — v2.9.2`)

> تحتوي هذه الوثيقة على ثلاثة نماذج مرجعية مطابقة لهيكل التقرير ذي الأقسام الـ `12` وقواعد الأدلة في [SKILL.md](../SKILL.md)، وتُستخدم لاختبار المدقق الآلي `scripts/validate_report.py`.

---

## النموذج 1: واجهة سليمة (`Zero Confirmed Defects`)

### 1. Executive Summary

تم تنفيذ تدقيق سريع (`Quick Audit`) على شاشة تفاصيل الفاتورة (`InvoiceDetailScreen`) في بيئة `Flutter Native (Android)` بالاتجاهين `RTL` و`LTR`. لم تُرصد أي عيوب مؤكدة في نطاق الكود الساكن والقياسات اللونية المفحوصة، بينما تبقى اختبارات التشغيل الفعلي (`E3`) مطلوبة لحسم حالات التمرير وتكبير النص.

### 2. Audit Scope

- **Audit Mode:** `Quick Audit`
- **Platform & Target:** `Flutter Native (Android)` — `RTL (ar)` & `LTR (en)`
- **Standards Applicability:** `WCAG2ICT` (إرشادي) + `Material Design 3` + توصية `Android 48×48 dp`
- **Files Covered:** `lib/features/invoices/invoice_detail_screen.dart`, `lib/core/theme/app_theme.dart`

### 3. Screen Context & User Goals

تتيح الشاشة للمحاسب مراجعة بنود الفاتورة وتأكيد الدفع أو طباعة الإيصال. وجود زرين متجاورين (`تأكيد الدفع` كـ `FilledButton` و`طباعة` كـ `OutlinedButton`) مبرر وظيفيًا لاختلاف المهمتين.

### 4. Design System Inventory

- النظام المركزي متوفر في `lib/core/theme/app_theme.dart` (`AppSpacing`: `4, 8, 12, 16, 24 dp`، `ColorScheme.fromSeed`).
- لم تُرصد تجاوزات صلبة (`Hardcoded Overrides`) في الشاشة المفحوصة.

### 5. Methodology & Evidence Types

- `E1` (Static Code Inspection): مراجعة الشجرة والتخطيط والرموز.
- `E4` (Color Contrast Tooling): فحص `3` أزواج لونية عبر `check_contrast_bridge.py` (`v1.0.0`).

### 6. Overall Findings

- `Critical`: `0` | `High`: `0` | `Medium`: `0` | `Low`: `0`
- `Confirmed`: `0` | `Likely`: `0` | `Needs Verification`: `0` *(مع `1` بند تحقق تشغيلي في القسم 11)*

### 7. Findings by Layer & Design Principle

لا توجد عيوب مؤكدة أو مرجحة في نطاق الفحص الحالي.

### 8. Cross-Screen Consistency Analysis

تتوافق تسميات الأزرار ومواضعها مع شاشة عرض الأسعار (`QuoteDetailScreen`) وفق `Internal Design Consistency`.

### 9. Visual Accessibility Observations

- `UID-A11Y-001` (`E4 — Confirmed Pass`): نسبة التباين بين نص المبلغ الإجمالي `#1A1C1E` وخلفية البطاقة `#FFFFFF` هي `16.95:1` (`SC 1.4.3 Pass`).

### 10. Prioritized Remediation Plan

لا توجد إجراءات معالجة مطلوبة حاليًا.

### 11. Verification Requirements

- اختبار `E3` على جهاز `Android` بمقاس `320dp` وتكبير نص `200%` للتحقق من عدم قصّ جدول البنود.

### 12. Limitations & Unverified Areas

- **ما ثبتت سلامته ضمن النطاق:** بنية المسافات (`AppSpacing`)، الخصائص المنطقية (`EdgeInsetsDirectional`)، والتباين اللوني للأزواج الثابتة الـ `3`.
- **ما لم يُفحص أصلًا:** لقطات الشاشة (`E2`) والتشغيل الفعلي (`E3`) وحالات `Focus` بلوحة المفاتيح؛ ولا يُفسر غياب الملاحظات هنا على أنه إثبات سلامة تشغيلية.

---

## النموذج 2: واجهة تحتوي مشكلات مؤكدة (`Confirmed Defects`)

### 1. Executive Summary

تم تنفيذ تدقيق شامل (`Comprehensive Audit`) على شاشة إنشاء الطلب (`OrderCreatePage`) على `Flutter Web (RTL/LTR)`. تم رصد `2` اكتشاف مؤكد (`1 P0` و`1 P1`).

### 2. Audit Scope

- **Audit Mode:** `Comprehensive Audit`
- **Platform & Target:** `Flutter Web` (`Chrome 131`) — `RTL (ar)` & `LTR (en)`
- **Standards Applicability:** `WCAG 2.2 Level AA` (إلزامي على الويب) + `Material Design 3`
- **Files Covered:** `lib/features/orders/order_create_page.dart`, `lib/core/theme/tokens.dart`

### 3. Screen Context & User Goals

شاشة إدخال بيانات عميل وإرسال طلب بيع جديد؛ المهمة الرئيسية هي تعبئة الحقول والضغط على زر `إرسال الطلب`.

### 4. Design System Inventory

- الثيم المركزي في `lib/core/theme/tokens.dart` (`spaceMd = 16px`, `primary = #1565C0`).

### 5. Methodology & Evidence Types

- `E1` (Static Code) + `E3` (Chrome DevTools `320×568` & Keyboard Tab) + `E4` (`check_contrast_bridge.py`).

### 6. Overall Findings

- `Critical`: `0` | `High`: `1` | `Medium`: `1` | `Low`: `0`
- `Confirmed`: `2` | `Likely`: `0` | `Needs Verification`: `0`

### 7. Findings by Layer & Design Principle

- **المعرّف:** `UID-001`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Focus Not Obscured (WCAG 2.4.11 — Applicable)`
- **الشدة والأولوية:** `High / P0`
- **نوع الدليل ومستوى الثقة:** `E3 — Confirmed` (`Source`: Chrome DevTools Keyboard Walkthrough, `Tool & Version`: Chrome 131, `Test Environment`: `320×568 CSS px / RTL`, `Tested Scope`: مسار إرسال الطلب، `Result`: زر `إرسال الطلب` محجوب بالكامل خلف الشريط السفلي الثابت عند التركيز، `Limitations`: فُحص على متصفح سطح المكتب فقط).
- **الموقع الدقيق:** شاشة `OrderCreatePage`، محدد العنصر `Key('submit_order_btn')`، خطوة إعادة الإنتاج: `Tab` متكرر حتى حقل الملاحظات ثم `Tab` للزر في عرض `320px`.
- **الدليل الفعلي والأثر:** الشريط السفلي (`height: 64px`) يغطي الزر بالكامل (`100% obscured`) مما يمنع مستخدم لوحة المفاتيح من رؤية التركيز.
- **المعالجة المقترحة:** إضافة `scrollPadding` بمقدار `80px` أو استدعاء `Scrollable.ensureVisible` عند `Focus` لضمان بقاء الزر ظاهرًا فوق الشريط الثابت.

- **المعرّف:** `UID-002`
- **الطبقة والمبدأ/المعيار:** `Layer 2 — Design Tokens & Spacing`
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code, `Tool & Version`: `ui-design-principles-auditor 2.9.2`, `Test Environment`: Dart AST/Text, `Tested Scope`: `order_create_page.dart`, `Result`: استخدام `EdgeInsets.all(13)` بدل `AppSpacing.md (16)`, `Limitations`: لا يشمل باقي الوحدات).
- **الموقع الدقيق:** `lib/features/orders/order_create_page.dart`، `OrderSummaryCard`، السطر `84`.
- **الدليل الفعلي والأثر:** قيمة صلبة `13px` تكسر محاذاة الحافة اليسرى/اليمنى مقارنةً ببطاقة العميل (`16px`).
- **المعالجة المقترحة:** استبدال `13` بـ `AppSpacing.md`.

### 8. Cross-Screen Consistency Analysis

مصطلحات الأزرار متسقة مع بقية مسار المبيعات.

### 9. Visual Accessibility Observations

- جميع الأزواج اللونية المفحوصة عبر `E4` اجتازت `SC 1.4.3` و`SC 1.4.11`.

### 10. Prioritized Remediation Plan

1. **`P0`:** إصلاح حجب التركيز في `UID-001`.
2. **`P1`:** توحيد الهامش في `UID-002`.

### 11. Verification Requirements

لا توجد بنود معلقة.

### 12. Limitations & Unverified Areas

- لم تُختبر بيئة `Safari / iOS WebKit` بعد.

---

## النموذج 3: واجهة تحتوي اشتباهات تحتاج تحققًا (`Likely / Needs Verification`)

### 1. Executive Summary

تم تنفيذ تدقيق سريع (`Quick Audit`) ساكن (`E1` فقط) على شاشة التقارير المالية (`ReportsOverviewScreen`). رُصد اشتباهان (`1 Likely`, `1 Needs Verification`) دون الجزم بهما لغياب التشغيل الفعلي (`E3`) ولقطة الشاشة (`E2`).

### 2. Audit Scope

- **Audit Mode:** `Quick Audit`
- **Platform & Target:** `Flutter Native (iOS)` — `RTL (ar)`
- **Standards Applicability:** `WCAG2ICT` + `Apple HIG`

### 3. Screen Context & User Goals

عرض ملخص المبيعات الشهرية مع بطاقة ترويجية بخلفية متدرجة (`LinearGradient`).

### 4. Design System Inventory

الرموز الأساسية في `lib/core/theme/app_colors.dart`.

### 5. Methodology & Evidence Types

- `E1` (Static Code Inspection) فقط؛ لم تتوفر لقطات شاشة (`E2`) أو جهاز تشغيل (`E3`).

### 6. Overall Findings

- `Critical`: `0` | `High`: `0` | `Medium`: `1` | `Low`: `0`
- `Confirmed`: `0` | `Likely`: `1` | `Needs Verification`: `0` *(مع `2` بنود تحقق في القسم 11)*

### 7. Findings by Layer & Design Principle

- **المعرّف:** `UID-003`
- **الطبقة والمبدأ/المعيار:** `Layer 3 — RTL/LTR Adaptability`
- **الشدة والأولوية:** `Medium / P2`
- **نوع الدليل ومستوى الثقة:** `E1 — Likely` (`Source`: Static Code, `Tool & Version`: `ui-design-principles-auditor 2.9.2`, `Test Environment`: Static, `Tested Scope`: `reports_overview_screen.dart`, `Result`: استخدام `EdgeInsets.only(left: 16)` داخل صف عربي, `Limitations`: يحتاج تشغيل `E3` في وضع `RTL` لتأكيد الانعكاس الفعلي).
- **الموقع الدقيق:** `lib/features/reports/reports_overview_screen.dart`، `SalesMetricRow`، السطر `112`.
- **الدليل الفعلي والأثر:** الهامش الثابت `left: 16` قد يظهر في الجانب الخاطئ عند تبديل الاتجاه إلى `RTL`.
- **المعالجة المقترحة:** استبداله بـ `EdgeInsetsDirectional.only(start: 16)`.

### 8. Cross-Screen Consistency Analysis

لم يُفحص عبر شاشات أخرى في وضع `Quick Audit`.

### 9. Visual Accessibility Observations

- نص العنوان فوق `LinearGradient` (`#1E88E5` إلى `#64B5F6`) لم يُحسب ذهنيًا؛ أُحيل إلى `Verification Requirements` (`E_GRADIENT_UNBOUNDED`).

### 10. Prioritized Remediation Plan

1. **`P2` (بعد التحقق):** تحويل `EdgeInsets.only(left: 16)` إلى `EdgeInsetsDirectional.only(start: 16)` (أولوية `P2` لكون الخلل `Medium` ومحصورًا في شاشة واحدة).

### 11. Verification Requirements

- **`UID-003` (`E3`):** تشغيل الشاشة في وضع `RTL` والتحقق بصريًا من محاذاة `SalesMetricRow`.
- **`UID-CTR-004` (`E3 + E4`):** استخراج أسوأ نقطة لونية خلف النص داخل منطقة التدرج وتمريرها عبر `check_contrast_bridge.py`.

### 12. Limitations & Unverified Areas

- غياب `E2` و`E3` يمنع الجزم بسلامة التخطيط أو التباين اللوني فوق التدرج؛ لذا صُنّفت الحالتان كـ `Likely` و`Needs Verification`.
