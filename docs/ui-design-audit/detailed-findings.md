# Detailed UI Design & Accessibility Audit Findings

> تقرير التدقيق التفصيلي وفق منهجية `ui-design-principles-auditor v2.9.1` (البنية ذات الطبقات الخمس والأقسام الـ 12 القياسية).

---

## 1. Executive Summary

تم تنفيذ تدقيق شامل (`Comprehensive Audit`) لواجهات المستخدم في مشروع **Sales Sector Frontend** (`Flutter 3.44.6 / Dart 3.12.2`) عبر **10 شاشات رئيسية** (بإجمالي **14 مسارًا** تشمل مسارات التفاصيل والحالة غير المصادق عليها) ضمن بيئة `AppShell`، باللغتين **العربية (RTL)** و**الإنجليزية (LTR)**، وفي المظهرين **الفاتح (Light)** و**الداكن (Dark)**، وعبر ثلاث أبعاد عرض (`1280×800`، `360×800`، `320×568` Reflow) ومع تكبير النص `200%` (`TextScaler 2.0`).

تم رصد **14 اكتشافًا** موثقًا بالأدلة الفعلية (`E1`–`E4`):

- **حرج (`Critical / P0`):** `1` (تجاوز عرضي `356px` في حاسبة التسعير عند `360px` يمنع استخدام القوائم المنسدلة).
- **مرتفع (`High / P0–P1`):** `5` (انفجار التخطيط `Overflow` عند `320px` وتكبير `200%` في التقارير، الكتالوج، عروض الأسعار، المدفوعات، والعملاء، إضافة إلى شريط الأدوات العلوي عند `200%`).
- **متوسط (`Medium / P1–P2`):** `6` (تباين `borderDefault` على عنصر `Chip`، عدم اتساق موضع الدرج الجانبي بين العملاء والكتالوج، فرض عرض `1600px` على جدول الفواتير، نصوص إنجليزية ثابتة في حالات الفراغ/الخطأ في أوامر البيع وعروض الأسعار، موضع `Positioned(right: -5)` غير المنطقي في متتبع المرتجعات، وحجم هدف اللمس `28×28` في زر نسخ رمز التتبع).
- **منخفض (`Low / P2`):** `2` (تجاوزات قيم صلبة متفرقة للألوان والهوامش `Colors.black` و`EdgeInsets.all(24)` بدل `SalesThemeTokens`).

---

### 2. Audit Scope

- **Audit Mode:** `Comprehensive Audit`
- **Platform & Target:** `Flutter` (Multi-platform: `Web`, `Android`, `iOS`, `Linux`, `macOS`, `Windows`) — `RTL (ar)` & `LTR (en)` — `Light` & `Dark`
- **Standards Applicability:**
  - `W3C WCAG 2.2 Level AA` (`Applicable` على `Flutter Web`؛ إرشادي عبر `WCAG2ICT` على المنصات الأصلية).
  - `Material Design 3` + `Flutter Accessibility Guideline API` + توصيات المنصات (`Android 48×48 dp`، `iOS 44×44 pt`).
  - `NN/g Usability Heuristics (#4)` + `C.R.A.P.` + `Gestalt Principles`.
- **Files Covered:** `lib/app/sales_app.dart`, `lib/core/themes/design_tokens.dart`, `lib/core/themes/sales_core_theme.dart`, `lib/core/widgets/sales_action_button.dart`, `lib/core/widgets/sales_confirm_dialog.dart`, `lib/core/widgets/sales_notice_banner.dart`, `lib/core/widgets/sales_status_badge.dart`, `lib/core/widgets/sales_monetary_field.dart`, `lib/ui/layouts/app_shell.dart`, `lib/ui/layouts/app_sidebar.dart`, `lib/ui/layouts/app_top_utility_bar.dart`, `lib/ui/routes/app_router.dart`, `lib/ui/screens/reports/reports_screen.dart`, `lib/ui/screens/customers/customers_screen.dart`, `lib/ui/screens/catalog/product_catalog_screen.dart`, `lib/ui/screens/catalog/widgets/create_product_drawer.dart`, `lib/ui/screens/pricing/pricing_simulator_screen.dart`, `lib/ui/screens/quotations/quotations_screen.dart`, `lib/ui/screens/orders/sales_orders_screen.dart`, `lib/ui/screens/orders/order_approvals_panel.dart`, `lib/ui/screens/deliveries/delivery_recording_screen.dart`, `lib/ui/screens/invoicing/invoicing_screen.dart`, `lib/ui/screens/payments/payments_screen.dart`, `lib/ui/screens/returns/sales_returns_screen.dart`, `lib/ui/screens/returns/return_lifecycle_stepper.dart`.

---

### 3. Screen Context & User Goals

| Screen ID | Screen Name | الغرض الوظيفي ومهمة المستخدم الأساسية |
| :--- | :--- | :--- |
| `SCR-01` | `ReportsScreen` (`/reports`) | متابعة ملخص المبيعات ومتأخرات التنفيذ وأعمار الديون عبر 3 تبويبات. |
| `SCR-02` | `CustomersScreen` (`/customers`, `/customers/:id`) | البحث عن العملاء، عرض ملف العميل وأهلية الفوترة، وتغيير الحالة أو إنشاء عميل. |
| `SCR-03` | `ProductCatalogScreen` (`/products`, `/products/:id`) | استعراض وتصفية المنتجات والخدمات، عرض التفاصيل، وإنشاء منتج جديد. |
| `SCR-04` | `PricingSimulatorScreen` (`/pricing-simulator`) | محاكاة التسعير باختيار العميل والأصناف والكميات والخصومات وحساب الضرائب. |
| `SCR-05` | `QuotationsScreen` (`/quotations`) | إنشاء عروض الأسعار، تأكيدها، وتحويلها إلى أوامر بيع. |
| `SCR-06` | `SalesOrdersScreen` (`/orders`) | مراجعة أوامر البيع، حالات التنفيذ/الفوترة/الدفع، واعتمادات فصل المهام (`SoD`). |
| `SCR-07` | `DeliveryRecordingScreen` (`/deliveries/new`) | تسجيل التسليم النهائي غير القابل للتراجع لسطور أمر البيع. |
| `SCR-08` | `InvoicingScreen` (`/invoices`) | إنشاء مسودات الفواتير، الترحيل التجاري، وإصدار إشعارات الدائن/المدين. |
| `SCR-09` | `PaymentsScreen` (`/payments`) | تسجيل المدفوعات والمقدمات، تخصيصها للفواتير، وإصدار الاسترداد. |
| `SCR-10` | `SalesReturnsScreen` (`/returns`) | متابعة دورة حياة المرتجع (مطلوب -> معتمد -> تم الفحص -> مكتمل). |

---

### 4. Design System Inventory

- **النظام المركزي (`Design Tokens`):** معرف بوضوح في [design_tokens.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/themes/design_tokens.dart) ومطبق عبر [sales_core_theme.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/themes/sales_core_theme.dart) و`SalesThemeTokens` (`ThemeExtension`).
- **الألوان (`SalesColors`):** مجموعتان مكتملتان (`light` و`dark`) تضم `bgCanvas`, `bgSurface`, `bgSubtle`, `borderDefault`, `borderControl`, `textPrimary`, `textSecondary`, `actionPrimary`, `onActionPrimary`, `focusRing` و4 أزواج دلالية (`success`, `warning`, `danger`, `info`).
- **المسافات (`SalesSpacing`):** مقياس `4px` (`4, 8, 12, 16, 24, 32, 48`).
- **الزوايا (`SalesBorderRadius`):** `small: 4`, `medium (control): 6`, `large: 12`, `extraLarge: 16`, `pill: 9999`.
- **الطباعة (`SalesTypography`):** مكدس خطوط يدعم العربية (`IBM Plex Sans Arabic`, `Noto Sans Arabic`, `Inter`, `Roboto`) + نمط رقمي جدولي (`tabularFigures`) باتجاه `LTR` عبر `SalesNumericText`.
- **المكونات المشتركة (`lib/core/widgets/`):** `SalesActionButton`, `SalesConfirmDialog`, `SalesDirectionalIcon`, `SalesMonetaryField`, `SalesNoticeBanner`, `SalesNumericText`, `SalesStatusBadge`.

---

### 5. Methodology & Evidence Types

- **`E1` (Static Code Inspection):** مراجعة شاملة لملفات الثيم، التخطيط، المكونات المشتركة، وجميع الشاشات العشر.
- **`E2` (Visual Inspection):** فحص **23 لقطة شاشة** (`PNG`) ملتقطة فعليًا في `docs/ui-design-audit/evidence/` بأبعاد `1280×800` و`320×568` بالوضعين `ar_light` و`en_dark`.
- **`E3` (Runtime / Responsive Verification):** تشغيل فعلي عبر `flutter test` على جميع المسارات العشرة في مقاسات `1280×800`، `360×800`، `320×568`، وتكبير النص `200%` (`textScaleFactor = 2.0`)، بالإضافة إلى تشغيل حزمة اختبارات المشروع (`a11y_rtl_integration_test.dart`, `navigation_shell_test.dart`, `theme_test.dart`: `28/28` ناجحة).
- **`E4` (Accessibility / Tooling Verification):**
  - فحص **32 زوجًا لونيًا** (`16` فاتح + `16` داكن) عبر جسر المهارة `check_contrast_bridge.py` (`color-contrast-auditor v1.0.0`).
  - تشغيل معايير `Flutter AccessibilityGuideline` (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`) عبر `flutter test` على الشاشات العشر.

---

### 6. Overall Findings

- `Critical`: `1` | `High`: `5` | `Medium`: `6` | `Low`: `2`
- `Confirmed`: `14` | `Likely`: `0` | `Needs Verification`: `0`
- **توزيع الأولويات:** `P0`: `3` | `P1`: `7` | `P2`: `4`

---

### 7. Findings by Layer & Design Principle

- **المعرّف:** `UID-001`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Reflow & Responsive Layout (WCAG 1.4.10 — Applicable)`
- **الشدة والأولوية:** `Critical / P0`
- **نوع الدليل ومستوى الثقة:** `E1 + E3 — Confirmed` (`Source`: Flutter Widget Test Runtime & Static Code, `Tool & Version`: Flutter 3.44.6 / `verify_details_test.dart`, `Test Environment`: `360×800` `ar_light` `scale=1.0` & `scale=2.0`, `Tested Scope`: `PricingSimulatorScreen`, `Result`: تجاوز عرضي `RenderFlex overflowed by 356 pixels on the right`, `Limitations`: محاكاة سطح المكتب/الهاتف داخل بيئة الاختبار)
- **الموقع الدقيق:** `lib/ui/screens/pricing/pricing_simulator_screen.dart`، `PricingSimulatorScreen.build`، الأسطر `197–302`.
- **الدليل الفعلي والأثر:** وضع `DropdownButtonFormField<CustomerViewModel>` و`DropdownButtonFormField<SellableItemViewModel>` داخل `Row` أفقي دون `isExpanded: true` ودون التكديس العمودي في الشاشات الضيقة (`< 600px`) يتسبب في تجاوز أفقي بمقدار `356px` على عرض `360px` مما يكسر اختيار العميل والصنف على الهواتف.
- **المعالجة المقترحة:** استخدام `LayoutBuilder` للتبديل إلى `Column` عند `maxWidth < SalesLayout.compactBreakpoint`، وتفعيل `isExpanded: true` في كلا حقلي `DropdownButtonFormField`.

- **المعرّف:** `UID-002`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Reflow (WCAG 1.4.10 — Applicable)`
- **الشدة والأولوية:** `High / P0`
- **نوع الدليل ومستوى الثقة:** `E1 + E2 + E3 — Confirmed` (`Source`: Runtime Test + Screenshot, `Tool & Version`: Flutter 3.44.6, `Test Environment`: `320×568` `ar_light`, `Tested Scope`: `ReportsScreen`, `Result`: `RenderFlex overflowed by 16 pixels on the bottom` في `evidence/reports_ar_light_reflow_320.png`, `Limitations`: تم الفحص في تبويب الملخص الافتراضي)
- **الموقع الدقيق:** `lib/ui/screens/reports/reports_screen.dart`، `ReportsScreen.build`، الأسطر `119–231`.
- **الدليل الفعلي والأثر:** فرض `maxHeight: constraints.maxHeight` مع `Column` غير قابل للتمرير يحتوي ترويسة ملتفة و`SalesNoticeBanner` و`TabBar` و`Expanded(TabBarView)` يترك ارتفاعًا غير كافٍ ويسبب قصًا وتجاوزًا سفليًا بمقدار `16px` في عرض `320×568` (موثق في `reports_ar_light_reflow_320.png`).
- **المعالجة المقترحة:** استخدام `NestedScrollView` أو إتاحة تمرير الترويسة والتنبيه مع `TabBarView` أو تحويل شريط الإشعار إلى شريط قابل للطي على العرض الضيق.

- **المعرّف:** `UID-003`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Reflow & Resize Text (WCAG 1.4.10 / 1.4.4 — Applicable)`
- **الشدة والأولوية:** `High / P0`
- **نوع الدليل ومستوى الثقة:** `E1 + E2 + E3 — Confirmed` (`Source`: Runtime Test + Screenshot, `Tool & Version`: Flutter 3.44.6, `Test Environment`: `320×568` (`scale=1.0`) & `360×800` (`scale=2.0`) `ar_light`, `Tested Scope`: `ProductCatalogScreen`, `Result`: `RenderFlex overflowed by 68 pixels on the bottom` عند `320px` و`433 pixels` عند `2.0x` في `evidence/products_ar_light_reflow_320.png`, `Limitations`: حالة فشل تحميل الشبكة في الاختبار)
- **الموقع الدقيق:** `lib/ui/screens/catalog/product_catalog_screen.dart`، `_buildListState`، الأسطر `273–290`.
- **الدليل الفعلي والأثر:** وضع `SalesNoticeBanner` داخل `Center` غير قابل للتمرير داخل `Expanded(Card(...))` يؤدي إلى تجاوز عمودي (`68px` عند `320px` و`433px` عند تكبير `200%`) يمنع رؤية زر "إعادة المحاولة" وقراءة تفاصيل الخطأ.
- **المعالجة المقترحة:** تغليف محتوى حالات الخطأ والفراغ داخل `SingleChildScrollView` داخل `Card`.

- **المعرّف:** `UID-004`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Reflow (WCAG 1.4.10 — Applicable)`
- **الشدة والأولوية:** `High / P1`
- **نوع الدليل ومستوى الثقة:** `E1 + E2 + E3 — Confirmed` (`Source`: Runtime Test + Screenshot, `Tool & Version`: Flutter 3.44.6, `Test Environment`: `320×568` `ar_light`, `Tested Scope`: `QuotationsScreen`, `Result`: `RenderFlex overflowed by 15 pixels on the right` في `evidence/quotations_ar_light_reflow_320.png`, `Limitations`: فُحص باللغة العربية الفاتحة)
- **الموقع الدقيق:** `lib/ui/screens/quotations/quotations_screen.dart`، `QuotationsScreen.build`، الأسطر `200–221`.
- **الدليل الفعلي والأثر:** استخدام `Row` لترويسة الشاشة مع العنوان وزرّي "العملاء" و"عرض جديد" دون التفاف (`Wrap`) يسبب تجاوزًا أفقيًا بمقدار `15px` على عرض `320px`، كما يظهر في لقطة `quotations_ar_light_reflow_320.png`.
- **المعالجة المقترحة:** استبدال `Row` بـ `Wrap(alignment: WrapAlignment.spaceBetween, spacing: tokens.spacing.medium, runSpacing: tokens.spacing.small)` كما في `SalesReturnsScreen` و`InvoicingScreen`.

- **المعرّف:** `UID-005`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Resize Text 200% (WCAG 1.4.4 — Applicable)`
- **الشدة والأولوية:** `High / P1`
- **نوع الدليل ومستوى الثقة:** `E1 + E3 — Confirmed` (`Source`: Runtime Test & Static Code, `Tool & Version`: Flutter 3.44.6, `Test Environment`: `360×800` `ar_light` `textScaleFactor=2.0`, `Tested Scope`: `AppTopUtilityBar`, `Result`: `RenderFlex overflowed by 10.0 pixels on the right` على شاشات متعددة عند `2.0x`, `Limitations`: فُحص مع معرّفات قصيرة نسبيًا)
- **الموقع الدقيق:** `lib/ui/layouts/app_top_utility_bar.dart`، `AppTopUtilityBar.build`، الأسطر `35–105`.
- **الدليل الفعلي والأثر:** شريط الأدوات العلوي يحتوي `IconButton` للقائمة + `Expanded` + `TextButton` ("English") + `IconButton` للمظهر + `PopupMenuButton` للمستخدم في `Row` واحد، وعند تكبير النص `200%` على عرض `360px` تتجاوز عناصر الـ `Row` العرض المتاح بمقدار `10px`.
- **المعالجة المقترحة:** دمج مبدل اللغة أو تقليص الحشو الأفقي عند العرض الضيق، أو نقل بعض أدوات الشريط إلى قائمة مزيد (`Overflow Menu`) تحت `compactBreakpoint`.

- **المعرّف:** `UID-006`
- **الطبقة والمبدأ/المعيار:** `Layer 3 — Adaptability & Text Scaling (WCAG 1.4.4 — Applicable)`
- **الشدة والأولوية:** `High / P1`
- **نوع الدليل ومستوى الثقة:** `E1 + E3 — Confirmed` (`Source`: Runtime Test & Static Code, `Tool & Version`: Flutter 3.44.6, `Test Environment`: `360×800` `ar_light` `textScaleFactor=2.0`, `Tested Scope`: `CustomersScreen`, `PaymentsScreen`, `PricingSimulatorScreen`, `Result`: تجاوز `43px` أسفل في العملاء، `76px` يمين في المدفوعات، و`260px` أسفل + `4px` يمين في التسعير, `Limitations`: فُحص في الحالة الافتراضية للشاشات)
- **الموقع الدقيق:** `lib/ui/screens/pricing/pricing_simulator_screen.dart` (السطر `406`)، `lib/ui/screens/customers/customers_screen.dart` (السطر `501`)، `lib/ui/screens/payments/payments_screen.dart` (السطر `407`).
- **الدليل الفعلي والأثر:** أزرار أسفل شاشة التسعير الثلاثة موضوعة داخل `Row` (السطر `406`) مما يسبب تجاوزًا عند التكبير، وترويسة المدفوعات في `Row` (السطر `407`) تتجاوز عند `2.0x`، كما أن حاوية `_CustomerList` ذات الارتفاع المقدر في `customers_screen.dart:510` تقصر عن استيعاب النصوص المضاعفة.
- **المعالجة المقترحة:** استبدال `Row` الأزرار والترويسات بـ `Wrap`، واعتماد ارتفاع ديناميكي أو `shrinkWrap: true` للقائمة المدمجة في `ListView` عند `maxWidth < 850`.

- **المعرّف:** `UID-007`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Non-text Contrast (WCAG 1.4.11 — Applicable)`
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 + E4 — Confirmed` (`Source`: `color-contrast-auditor v1.0.0` via `check_contrast_bridge.py`, `Tool & Version`: `check_contrast_bridge.py / color-contrast-auditor 1.0.0`, `Test Environment`: Static Token Verification (`flutter`), `Tested Scope`: `OrderApprovalsPanel` & `SalesColors.borderDefault`, `Result`: `LIGHT_borderDefault_on_bgSurface` = `1.45:1` (`Fail SC 1.4.11`) و`DARK_borderDefault_on_bgSurface` = `1.42:1` (`Fail SC 1.4.11`), `Limitations`: ينطبق فقط عندما يُستخدم `borderDefault` كحد وحيد لمكون واجهة مستخدم تفاعلي أو دلالي)
- **الموقع الدقيق:** `lib/ui/screens/orders/order_approvals_panel.dart`، `_ApprovalItem.build`، السطر `130`.
- **الدليل الفعلي والأثر:** رغم التحذير الصريح في `design_tokens.dart:133` بعدم استخدام `borderDefault` كحد لمكونات الواجهة، يستخدم `Chip` في لوحة الاعتمادات `side: BorderSide(color: tokens.colors.borderDefault)` بنسبة تباين `1.45:1` (فاتح) و`1.42:1` (داكن)، وهي أقل من `3.0:1`.
- **المعالجة المقترحة:** استبدال `tokens.colors.borderDefault` بـ `tokens.colors.borderControl` (`3.32:1` فاتح، `3.77:1` داكن) في `order_approvals_panel.dart:130`.

- **المعرّف:** `UID-008`
- **الطبقة والمبدأ/المعيار:** `Layer 2 — Internal Design Consistency (NN/g #4)`
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code Inspection, `Tool & Version`: `ui-design-principles-auditor 2.9.1`, `Test Environment`: Dart Source, `Tested Scope`: `CustomersScreen` vs `ProductCatalogScreen`, `Result`: تعارض موضع وحاوية فتح درج الإنشاء, `Limitations`: فُحص من الكود الساكن)
- **الموقع الدقيق:** `lib/ui/screens/catalog/product_catalog_screen.dart`، الأسطر `232–239` مقارنةً بـ `lib/ui/screens/customers/customers_screen.dart`، الأسطر `636–656`.
- **الدليل الفعلي والأثر:** يفتح `CreateCustomerDrawer` في `end: 0` مع خلفية معتمة (`Modal Scrim`) وعرض متجاوب `clamp(0.0, 480.0)`، بينما يفتح `CreateProductDrawer` في الجهة المعاكسة (`left` في LTR و`right` في RTL أي `start: 0`) وبعرض ثابت `420px` (يتجاوز عرض `320px`/`360px`) ودون خلفية معتمة.
- **المعالجة المقترحة:** توحيد الدرجين باستخدام `PositionedDirectional(top: 0, bottom: 0, end: 0)` وخلفية معتمة وعرض متجاوب `clamp(0.0, 420.0)` في `ProductCatalogScreen` و`CreateProductDrawer`.

- **المعرّف:** `UID-009`
- **الطبقة والمبدأ/المعيار:** `Layer 3 — Localization & Bilingual Consistency`
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code Inspection, `Tool & Version`: `ui-design-principles-auditor 2.9.1`, `Test Environment`: Dart Source (`ar` locale), `Tested Scope`: `SalesOrdersScreen`, `QuotationsScreen`, `CreateProductDrawer`, `Result`: ظهور نصوص إنجليزية ثابتة في الواجهة العربية, `Limitations`: رصد ساكن للنصوص الظاهرة في حالات الفراغ/الخطأ)
- **الموقع الدقيق:** `lib/ui/screens/orders/sales_orders_screen.dart` (الأسطر `305, 311`)، `lib/ui/screens/quotations/quotations_screen.dart` (السطر `268`)، `lib/ui/screens/catalog/widgets/create_product_drawer.dart` (الأسطر `52–56, 139–160`).
- **الدليل الفعلي والأثر:** عند تفعيل اللغة العربية (`ar`) تظهر رسائل `'Unable to load sales orders'` و`'No sales orders found'` و`'No quotations available.'` ورسائل التحقق `'Discard draft?'` و`'Required'` بالإنجليزية فقط، مما يخلّ بالاتساق اللغوي وتجربة المستخدم العربي.
- **المعالجة المقترحة:** تعريب جميع النصوص السابقة باستخدام شرط `_isArabic` أسوةً ببقية الشاشات.

- **المعرّف:** `UID-010`
- **الطبقة والمبدأ/المعيار:** `Layer 3 — RTL/LTR Directionality`
- **الشدة والأولوية:** `Medium / P1`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code Inspection, `Tool & Version`: `ui-design-principles-auditor 2.9.1`, `Test Environment`: Dart Source (`RTL`), `Tested Scope`: `ReturnLifecycleStepper`, `Result`: استخدام `Positioned(right: -5)` الصريح بدل `PositionedDirectional`, `Limitations`: تأثير بصري موضعي على شارة الإكمال)
- **الموقع الدقيق:** `lib/ui/screens/returns/return_lifecycle_stepper.dart`، `_StageItem.build`، الأسطر `137–141`.
- **الدليل الفعلي والأثر:** وضع علامة الصح الصغيرة باستخدام `Positioned(right: -5, bottom: -3)` لا ينعكس منطقيًا في وضع RTL، كما أن `Icon(Icons.check, size: 14)` لا يرث لون الحالة `color`.
- **المعالجة المقترحة:** استبدالها بـ `PositionedDirectional(end: -5, bottom: -3, child: Icon(Icons.check, size: 14, color: color))`.

- **المعرّف:** `UID-011`
- **الطبقة والمبدأ/المعيار:** `Layer 4 — Target Size Platform Guideline (Android 48×48 dp / iOS 44×44 pt)`
- **الشدة والأولوية:** `Medium / P2`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code Inspection, `Tool & Version`: `ui-design-principles-auditor 2.9.1`, `Test Environment`: Dart Source, `Tested Scope`: `SalesNoticeBanner`, `Result`: `minimumSize: const Size.square(28)` أقل من توصية Android `48×48 dp` وiOS `44×44 pt`, `Limitations`: يستوفي `WCAG 2.5.8` (`28×28 >= 24×24`) لكنه دون توصية المنصات اللمسية)
- **الموقع الدقيق:** `lib/core/widgets/sales_notice_banner.dart`، `SalesNoticeBanner.build`، السطر `130`.
- **الدليل الفعلي والأثر:** تقليص حجم زر نسخ `correlationId` إلى `28×28` يصعّب النقر باللمس على شاشات الهواتف مقارنة بتوصيات `Material 3 (48×48)` و`Apple HIG (44×44)`.
- **المعالجة المقترحة:** إزالة `minimumSize: const Size.square(28)` للاعتماد على `tokens.density.controlHeight` (`40dp` / `48dp` مع `MaterialTapTargetSize.padded`).

- **المعرّف:** `UID-012`
- **الطبقة والمبدأ/المعيار:** `Layer 1 & Layer 3 — Responsive Table Layout`
- **الشدة والأولوية:** `Medium / P2`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code Inspection, `Tool & Version`: `ui-design-principles-auditor 2.9.1`, `Test Environment`: Dart Source (`1280×800`), `Tested Scope`: `InvoicingScreen`, `Result`: فرض `tableWidth = 1600.0` عند `maxWidth < 1600`, `Limitations`: يظهر فقط عند وجود قائمة فواتير)
- **الموقع الدقيق:** `lib/ui/screens/invoicing/invoicing_screen.dart`، `_InvoiceList.build`، السطر `739`.
- **الدليل الفعلي والأثر:** إجبار جدول الفواتير المكون من 5 أعمدة على عرض `1600px` يفرض تمريرًا أفقيًا غير مبرر حتى على شاشات سطح المكتب القياسية (`1280px` و`1440px`) رغم كفاية العرض لاحتواء الأعمدة الخمسة.
- **المعالجة المقترحة:** تخفيض الحد الأدنى إلى `760.0` أو استخدام `constraints.maxWidth < 760 ? 760.0 : constraints.maxWidth`.

- **المعرّف:** `UID-013`
- **الطبقة والمبدأ/المعيار:** `Layer 2 — Design Tokens (Hardcoded Color)`
- **الشدة والأولوية:** `Low / P2`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code Inspection, `Tool & Version`: `ui-design-principles-auditor 2.9.1`, `Test Environment`: Dart Source, `Tested Scope`: `CustomersScreen`, `Result`: استخدام `Colors.black.withValues(alpha: 0.35)` بدل الرمز المركزي, `Limitations`: أثر بصري طفيف)
- **الموقع الدقيق:** `lib/ui/screens/customers/customers_screen.dart`، `CustomersScreen.build`، السطر `641`.
- **الدليل الفعلي والأثر:** تجاوز `Colors.black` مباشرةً بدل `tokens.colors.textPrimary.withValues(alpha: 0.4)` (المستخدم في `session_expired_modal.dart:15`).
- **المعالجة المقترحة:** استبدالها برمز من `SalesThemeTokens` أو `Theme.of(context).colorScheme.scrim`.

- **المعرّف:** `UID-014`
- **الطبقة والمبدأ/المعيار:** `Layer 2 — Design Tokens (Hardcoded Spacing)`
- **الشدة والأولوية:** `Low / P2`
- **نوع الدليل ومستوى الثقة:** `E1 — Confirmed` (`Source`: Static Code Inspection, `Tool & Version`: `ui-design-principles-auditor 2.9.1`, `Test Environment`: Dart Source, `Tested Scope`: `CustomersScreen`, `QuotationsScreen`, `Reports Tabs`, `SessionExpiredModalOverlay`, `Result`: استخدام `EdgeInsets.all(24)` و`EdgeInsets.all(16)` صلبة بدل `tokens.spacing`, `Limitations`: القيم تطابق المقياس رقميًا لكنها غير مربوطة بالـ Token)
- **الموقع الدقيق:** `lib/ui/screens/customers/customers_screen.dart` (الأسطر `534, 544, 600`)، `lib/ui/screens/quotations/quotations_screen.dart` (السطر `267`)، `lib/ui/widgets/session_expired_modal.dart` (الأسطر `20, 22`).
- **الدليل الفعلي والأثر:** قيم حشو صلبة تمنع التعديل المركزي لمقياس `SalesSpacing`.
- **المعالجة المقترحة:** استبدالها بـ `tokens.spacing.largeMedium` (`24`) و`tokens.spacing.medium` (`16`).

---

### 8. Cross-Screen Consistency Analysis

- **أ. الاتساق العالي (نقاط القوة):**
  - جميع الشاشات تستخدم `SalesLayout.maxContentWidth` (`1440px`) و`SafeArea` و`tokens.spacing.medium` (`16px`) كهامش خارجي موحد.
  - جميع الشاشات تلتزم بعرض الأرقام والمبالغ والمعرفات عبر `SalesNumericText` أو `Directionality(textDirection: TextDirection.ltr)` مع `SalesFonts.numeric`.
  - إقران اللون بالأيقونة والنص (`SC 1.4.1`) مطبق بانضباط في `SalesStatusBadge` و`SalesNoticeBanner`.
- **ب. الاختلافات المرصودة عبر الشاشات (`NN/g #4`):**
  - **نمط درج الإنشاء (`Create Drawer`):** `CustomersScreen` يضعه في `end: 0` مع خلفية معتمة وعرض متجاوب، بينما `ProductCatalogScreen` يضعه في `start: 0` بعرض ثابت `420px` ودون خلفية معتمة (`UID-008`).
  - **التعامل مع ترويسة الشاشة على المقاسات الضيقة:** شاشات مثل `SalesReturnsScreen` و`InvoicingScreen` تستخدم `Wrap`، بينما `QuotationsScreen` و`PaymentsScreen` تستخدم `Row` مما يسبب تجاوزًا عند `320px` أو `2.0x` (`UID-004`, `UID-006`).
  - **تعريب حالات الخطأ والفراغ:** معظم الشاشات تعرّب الحالتين، بينما `SalesOrdersScreen` و`QuotationsScreen` تتركان نصوصًا إنجليزية ثابتة (`UID-009`).

---

### 9. Visual Accessibility Observations

- **نتائج `E4` (`color-contrast-auditor v1.0.0` عبر `check_contrast_bridge.py`):**
  - اجتازت **30 من أصل 32** زوجًا لونيًا في الوضعين الفاتح والداكن:
    - نصوص أساسية وثانوية (`textPrimary` `15.8:1` فاتح / `15.89:1` داكن، `textSecondary` `6.39:1` فاتح / `5.94:1` داكن — `SC 1.4.3 Pass`).
    - الأزرار الأساسية (`onActionPrimary` على `actionPrimary`: `5.19:1` فاتح / `6.11:1` داكن — `SC 1.4.3 Pass`).
    - جميع الشارات والتنبيهات الدلالية (`success`: `6.64:1` / `7.86:1`، `warning`: `6.58:1` / `8.14:1`، `danger`: `6.86:1` / `6.64:1`، `info`: `6.68:1` / `7.92:1` — `SC 1.4.3 Pass`).
    - حدود التحكم (`borderControl`: `3.32:1` فاتح / `3.77:1` داكن) وحلقة التركيز (`focusRing`: `7.59:1` فاتح / `8.89:1` داكن — `SC 1.4.11 Pass`).
  - إخفاق `2` زوج عند استخدام `borderDefault` كحد مكون (`1.45:1` فاتح / `1.42:1` داكن — موثق في `UID-007`).
- **نتائج `Flutter AccessibilityGuideline` (`E3/E4`):**
  - `androidTapTargetGuideline`: **اجتياز (`PASS`)** عبر جميع الشاشات العشر.
  - `iOSTapTargetGuideline`: **اجتياز (`PASS`)** عبر جميع الشاشات العشر.
  - `labeledTapTargetGuideline`: **اجتياز (`PASS`)** عبر جميع الشاشات العشر.
  - `textContrastGuideline`: **اجتياز (`PASS`)** في الوضع الفاتح والداكن المستقرين (بعد استبعاد حالة الانتقال اللحظي للثيم `200ms`).

---

### 10. Prioritized Remediation Plan

1. **`P0` (`UID-001`):** جعل حقول اختيار العميل والصنف في `PricingSimulatorScreen` متكدسة عموديًا تحت `600px` مع `isExpanded: true`.
2. **`P0` (`UID-002`):** معالجة تجاوز الارتفاع `16px` في `ReportsScreen` عند `320×568` بإتاحة التمرير للترويسة والتنبيه مع المحتوى.
3. **`P0` (`UID-003`):** تغليف حالات الخطأ والفراغ في `ProductCatalogScreen` داخل `SingleChildScrollView`.
4. **`P1` (`UID-004`, `UID-005`, `UID-006`):** تحويل ترويسات `QuotationsScreen` و`PaymentsScreen` وأزرار أسفل `PricingSimulatorScreen` إلى `Wrap`، ومعالجة شريط الأدوات العلوي `AppTopUtilityBar` عند تكبير `200%`، وتعديل قائمة `CustomersScreen` المدمجة.
5. **`P1` (`UID-007`):** استبدال `borderDefault` بـ `borderControl` في `Chip` بملف `order_approvals_panel.dart`.
6. **`P1` (`UID-008`, `UID-009`, `UID-010`):** توحيد موضع وحاوية `CreateProductDrawer`، تعريب النصوص الإنجليزية الثابتة في أوامر البيع وعروض الأسعار ودرج المنتج، وتصحيح `PositionedDirectional` في `ReturnLifecycleStepper`.
7. **`P2` (`UID-011`, `UID-012`, `UID-013`, `UID-014`):** توسيع هدف اللمس لزر نسخ `correlationId`، ضبط عرض جدول الفواتير، واستبدال القيم الصلبة المتبقية بـ `SalesThemeTokens`.

---

### 11. Verification Requirements

- اختبار `E3` لحالتي `Keyboard Focus` (`WCAG 2.4.7` و`2.4.11 Focus Not Obscured`) داخل `CreateCustomerDrawer` و`CreateProductDrawer` المفتوحين على شاشات `320px` و`1280px` عبر متصفح فعلي (`Flutter Web / Chrome`)، حيث لم تتوفر بيئة خادم خلفي حية أثناء الفحص الساكن والاختباري.
- اختبار `E3` لشاشات البيانات الممتلئة (`Populated State`) في `ReportsScreen` و`ProductCatalogScreen` و`PricingSimulatorScreen` مع بيانات حية طويلة النص للتأكد من عدم قصّ الجداول والبطاقات بعد إصلاح `P0`.

---

### 12. Limitations & Unverified Areas

- **ما ثبتت سلامته ضمن النطاق:**
  - نظام التصميم المركزي (`SalesColors`, `SalesTypography`, `SalesSpacing`, `SalesBorderRadius`) وتباين الألوان (`30/32` زوجًا لونيًا اجتازت `SC 1.4.3 / 1.4.11`).
  - اجتياز `androidTapTargetGuideline` و`iOSTapTargetGuideline` و`labeledTapTargetGuideline` و`textContrastGuideline` في الحالة المستقرة عبر جميع الشاشات العشر.
  - سلامة `OrdersScreen` و`DeliveryRecordingScreen` و`InvoicingScreen` و`SalesReturnsScreen` من أي تجاوز (`Overflow`) في `1280×800` و`360×800` و`320×568` وعند تكبير `200%`.
- **ما لم يُفحص أصلًا:**
  - تشغيل التطبيق أمام خادم API حي (`Live Backend`)، لذلك ظهرت حالات تحميل/خطأ الشبكة في بعض لقطات الشاشة (`reports`, `products`, `payments`).
  - لم تُفحص لقطات الشاشة في بيئة `iOS Safari` أو جهاز `Android` فعلي؛ اقتصرت الاختبارات التشغيلية على `Flutter Test` (`Linux VM`) مع محاكاة المقاسات.
  - عدم وجود خطوط عربية مخصصة مضمنة في `pubspec.yaml` أدى إلى ظهور مربعات بديلة (`Tofu`) للحروف العربية في محرك رسم اختبار `flutter_test` (بينما التخطيط والاتجاهية `RTL` والأبعاد حقيقية ودقيقة).
