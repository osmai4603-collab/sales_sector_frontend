# الخطة التنفيذية — تضمين وإعادة هيكلة شاشات Stitch وتفعيل AppShell والتنقل (`stitch_ui_integration`)

- **نوع الخطة:** `stitch_ui_integration`
- **الغرض:** تضمين الشاشات المولدة في `stitch_arabic_enterprise_o2c_system/flutter_*.dart` داخل بنية `lib/` النظيفة، وإزالة التكرار (Sidebar / TopBar / Theme / Tokens) عبر `AppShell` موحد، وتفعيل التوجيه والتنقل الكامل (`GoRouter`) المتوافق مع وثائق `docs/ux/` و`docs/ui-requirements/`.
- **المرجع:**
  - [`docs/ux/03-information-architecture.md`](ux/03-information-architecture.md) (`UX-IA-001`..`014`)
  - [`docs/ux/04-navigation-and-flows.md`](ux/04-navigation-and-flows.md) (`UX-NAV-001`..`011`, `UX-JNY-001`..`009`)
  - [`docs/ux/05-screen-specifications.md`](ux/05-screen-specifications.md) (`UX-SCR-001`..`011`, `UX-CMP-001`..`008`)
  - [`docs/ux/design.md`](ux/design.md) و[`lib/core/themes/design_tokens.dart`](../lib/core/themes/design_tokens.dart)
  - [`docs/ui-requirements/04-ia-and-screens.md`](ui-requirements/04-ia-and-screens.md)
  - مهارات الحوكمة: [`.agent/skills/execution_plan_safety/README.md`](../.agent/skills/execution_plan_safety/README.md)
- **تاريخ الإنشاء:** 2026-12-11
- **آخر تحديث:** 2026-12-11
- **اعتماد P1:** معتمدة في 2026-12-11 بعد اجتياز الاختبارات والتحليل المرحلي.
- **اعتماد P3:** معتمدة في 2026-12-11 بعد اجتياز 18 اختبارًا والتحليل المرحلي.

---

## 0. ملخص إعادة الهيكلة وملفات الخطة المقسمة

كشفت مراجعة الملفات الـ 14 في `stitch_arabic_enterprise_o2c_system/flutter_*.dart` (~33,000 سطر) عن أن كل ملف مبني كنموذج أولي مستقل (`Standalone Prototype`) يكرر:

1. لوحة ألوان وخطوط ومسافات خاصة به (`*Palette`, `*Spacing`, `*Radii`, `*Typography`) بدل استخدام [`SalesThemeTokens`](../lib/core/themes/design_tokens.dart) و[`SalesCoreTheme`](../lib/core/themes/sales_core_theme.dart).
2. شريط علوي مكرر (`*TopUtilityBar`) وقائمة جانبية مكررة (`*NavigationSidebar`, `_SidebarNavTile`).
3. هيكل `Scaffold` كامل لكل شاشة مما يمنع التنقل الموحد ويسبب تكرار الحالة.
4. انقسام بعض الشاشات المنطقية على أكثر من ملف:
   - `SCR-010` (التقارير) مقسم على 3 ملفات (`flutter_ux_scr_001_ux_scr_010.dart`، `flutter_ux_scr_010_1.dart`، `flutter_ux_scr_010_2.dart`) ويجب دمجه في شاشة واحدة ذات 3 تبويبات مع query parameters (`?tab=&from=&to=`).
   - `SCR-003` (الكتالوج) مقسم على ملفين (`flutter_ux_scr_003_1.dart` للعرض، و`flutter_ux_scr_003_2.dart` لدرج الإنشاء) ويجب دمجهما في `ProductCatalogScreen` واحدة مع Slide-Over Drawer.

### ملفات التفاصيل المقسمة داخل `docs/plans/stitch_ui_integration/`

| الملف | المحتوى |
| --- | --- |
| [01-phase-foundation-appshell-routing.md](plans/stitch_ui_integration/01-phase-foundation-appshell-routing.md) | تفاصيل المرحلة `P1`: الثيم الموحد، `AppShell`، `GoRouter`، حارس الجلسة `SCR-001`، وتحديث `SalesApp` |
| [02-phase-ready-screens.md](plans/stitch_ui_integration/02-phase-ready-screens.md) | تفاصيل المرحلة `P2`: الشاشات الجاهزة (`SCR-010`, `SCR-003`, `SCR-004`) |
| [03-phase-conditional-o2c-screens.md](plans/stitch_ui_integration/03-phase-conditional-o2c-screens.md) | تفاصيل المرحلة `P3`: شاشات دورة المبيعات المشروطة (`SCR-002`, `SCR-005`, `SCR-006`, `SCR-007`, `SCR-008`) |
| [04-phase-partially-blocked-screens.md](plans/stitch_ui_integration/04-phase-partially-blocked-screens.md) | تفاصيل المرحلة `P4`: الشاشات المحجوبة جزئيًا (`SCR-009`, `SCR-011`) |
| [05-phase-integration-verification-cleanup.md](plans/stitch_ui_integration/05-phase-integration-verification-cleanup.md) | تفاصيل المرحلة `P5`: اختبارات التكامل والتنقل، الفحص الساكن، والمراجعة النهائية |

---

## 1. المراحل

| المرحلة | الهدف | المهام | الاعتماديات |
| --- | --- | --- | --- |
| `P1` | تأسيس البنية المشتركة: توحيد الرموز، بناء `AppShell` الموحد، تفعيل `GoRouter`، ودمج حارس الجلسة `SCR-001` في `SalesApp` | `P1-01`، `P1-02`، `P1-03`، `P1-04`، `P1-05` | لا شيء |
| `P2` | تضمين وإعادة هيكلة الشاشات الجاهزة (`Ready Path`: `SCR-010`, `SCR-003`, `SCR-004`) داخل `lib/ui/screens/` وربطها بـ `AppShell` | `P2-01`، `P2-02`، `P2-03` | `P1` (اكتمال جميع مهامها واعتماد المرحلة) |
| `P3` | تضمين وإعادة هيكلة شاشات دورة O2C المشروطة (`SCR-002`, `SCR-005`, `SCR-006`, `SCR-007`, `SCR-008`) مع حواجز النواقص (`GAP-*`) وSoD | `P3-01`، `P3-02`، `P3-03`، `P3-04`، `P3-05` | `P1` (اكتمال جميع مهامها واعتماد المرحلة) |
| `P4` | تضمين وإعادة هيكلة الشاشات المحجوبة جزئيًا (`SCR-009`, `SCR-011`) مع عزل الإجراءات المحجوبة (`GAP-008`, `GAP-009`, `GAP-015`) | `P4-01`، `P4-02` | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-05` (للربط المتبادل مع الفواتير) |
| `P5` | التحقق الشامل من التنقل، التجاوب، RTL/LTR، الفحص الساكن، وتحديث التوثيق | `P5-01`، `P5-02`، `P5-03` | `P2`، `P3`، `P4` (اكتمال جميع مهامها واعتماد المراحل) |

---

## 2. حالة المهام

| المهمة | المرحلة | الحالة | الاعتماديات | سبب الحجب/الإجراء المطلوب | ملف ARD |
| --- | --- | --- | --- | --- | --- |
| `P1-01` | `P1` | معتمدة | لا شيء | مكتملة ومتحققة | — |
| `P1-02` | `P1` | معتمدة | `P1-01` | مكتملة ومتحققة | — |
| `P1-03` | `P1` | معتمدة | `P1-02` | مكتملة ومتحققة | — |
| `P1-04` | `P1` | معتمدة | `P1-01`، `P1-02` | مكتملة ومتحققة | — |
| `P1-05` | `P1` | معتمدة | `P1-03`، `P1-04` | مكتملة ومتحققة | — |
| `P2-01` | `P2` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | 2026-12-11 |
| `P2-02` | `P2` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | 2026-12-11 |
| `P2-03` | `P2` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | 2026-12-11 |
| `P3-01` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | 2026-12-11 |
| `P3-02` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | 2026-12-11 |
| `P3-03` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | 2026-12-11 |
| `P3-04` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-03` | مكتملة ومتحققة | 2026-12-11 |
| `P3-05` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-03` | مكتملة ومتحققة | 2026-12-11 |
| `P4-01` | `P4` | معلقة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-05` | — | — |
| `P4-02` | `P4` | معلقة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-05` | — | — |
| `P5-01` | `P5` | معلقة | `P2`، `P3`، `P4` (اكتمال جميع مهامها واعتماد المراحل) | — | — |
| `P5-02` | `P5` | معلقة | `P5-01` | — | — |
| `P5-03` | `P5` | معلقة | `P5-02` | — | — |

---

## 3. الاعتماديات والتوازي

### 3.1 خريطة الاعتماديات

| المهمة | تعتمد على |
| --- | --- |
| `P1-01` | لا شيء |
| `P1-02` | `P1-01` |
| `P1-03` | `P1-02` |
| `P1-04` | `P1-01`، `P1-02` |
| `P1-05` | `P1-03`، `P1-04` |
| `P2-01` | `P1` (اعتماد المرحلة) |
| `P2-02` | `P1` (اعتماد المرحلة) |
| `P2-03` | `P1` (اعتماد المرحلة) |
| `P3-01` | `P1` (اعتماد المرحلة) |
| `P3-02` | `P1` (اعتماد المرحلة) |
| `P3-03` | `P1` (اعتماد المرحلة) |
| `P3-04` | `P1` (اعتماد المرحلة)، `P3-03` |
| `P3-05` | `P1` (اعتماد المرحلة)، `P3-03` |
| `P4-01` | `P1` (اعتماد المرحلة)، `P3-05` |
| `P4-02` | `P1` (اعتماد المرحلة)، `P3-05` |
| `P5-01` | `P2`، `P3`، `P4` (اعتماد المراحل) |
| `P5-02` | `P5-01` |
| `P5-03` | `P5-02` |

### 3.2 مجموعات التنفيذ المتوازي المرشحة (بعد فحص الطبقات الخمس)

| المجموعة | المهام | اعتمادياتها | التداخل والقيود | حالة السماح بالتوازي |
| --- | --- | --- | --- | --- |
| `A` | `P1-03`، `P1-04` | كلاهما يعتمد على `P1-02` | `P1-03` يربط `app_router.dart` مع `SessionScopeGuard` الذي يبنيه `P1-04` | `CONDITIONAL` (تثبيت واجهة `SessionScopeGuard` أولًا ثم التنفيذ المتوازي في ملفات منفصلة) |
| `B` | `P2-01`، `P2-02`، `P2-03` | تعتمد جميعها على اعتماد `P1` | لكل مهمة مجلد شاشات مستقل تحت `lib/ui/screens/`، مع تعديل مشترك في `app_router.dart` لربط الشاشات الحقيقية | `CONDITIONAL` (ملفات الشاشات `SAFE` بالتوازي؛ ربط `app_router.dart` يتم عبر مالك واحد عند الدمج) |
| `C` | `P3-01`، `P3-02`، `P3-03` | تعتمد جميعها على اعتماد `P1` | مجلدات شاشات مستقلة؛ `P3-02` و`P3-03` يستوردان روابط مسارات من `app_routes.dart` (قراءة فقط) | `CONDITIONAL` (ملفات الشاشات `SAFE` بالتوازي؛ تحديث `app_router.dart` تتابعي عبر مسؤول الدمج) |
| `D` | `P3-04`، `P3-05` | تعتمدان على `P3-03` | مجلدا `deliveries/` و`invoicing/` منفصلان تمامًا | `CONDITIONAL` (بناء الشاشات متوازٍ؛ دمج المسارات في `app_router.dart` عبر مسؤول الدمج) |
| `E` | `P4-01`، `P4-02` | تعتمدان على `P3-05` | مجلدا `payments/` و`returns/` منفصلان تمامًا | `CONDITIONAL` (بناء الشاشات متوازٍ؛ دمج المسارات في `app_router.dart` عبر مسؤول الدمج) |

### 3.3 ملكية الملفات والتنسيق والدمج

| المهمة | الملفات/الحزم التي تملك حق تعديلها | الملفات المشتركة المحظور تعديلها دون تنسيق | مسؤول التنسيق/الدمج |
| --- | --- | --- | --- |
| `P1-01` | `lib/core/themes/*`, `lib/core/widgets/*` | `lib/app/sales_app.dart` | منسق `P1` |
| `P1-02` | `lib/ui/layouts/app_shell.dart`, `lib/ui/layouts/app_sidebar.dart`, `lib/ui/layouts/app_top_utility_bar.dart`, `lib/ui/layouts/navigation_items.dart` | `lib/core/themes/*` | منسق `P1` |
| `P1-03` | `lib/ui/routes/app_routes.dart`, `lib/ui/routes/app_router.dart` | `lib/ui/layouts/*` | منسق `P1` |
| `P1-04` | `lib/ui/widgets/session_expired_modal.dart`, `lib/ui/widgets/global_error_banner.dart`, `lib/ui/layouts/session_scope_guard.dart` | `lib/core/network/session_controller.dart`, `lib/ui/routes/app_router.dart` | منسق `P1` |
| `P1-05` | `lib/app/sales_app.dart`, `lib/app/sales_home_screen.dart` | `lib/ui/routes/app_router.dart` | منسق `P1` |
| `P2-01` | `lib/ui/screens/reports/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P2`) |
| `P2-02` | `lib/ui/screens/catalog/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P2`) |
| `P2-03` | `lib/ui/screens/pricing/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P2`) |
| `P3-01` | `lib/ui/screens/customers/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P3`) |
| `P3-02` | `lib/ui/screens/quotations/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P3`) |
| `P3-03` | `lib/ui/screens/orders/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P3`) |
| `P3-04` | `lib/ui/screens/deliveries/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P3`) |
| `P3-05` | `lib/ui/screens/invoicing/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P3`) |
| `P4-01` | `lib/ui/screens/payments/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P4`) |
| `P4-02` | `lib/ui/screens/returns/*` | `lib/ui/routes/app_router.dart` | منسق الدمج (`P4`) |
| `P5-01..03` | `test/*`, `docs/*` | `lib/**` (قراءة وإصلاح محدود بموافقة) | منسق `P5` |

---

## 4. ضوابط سلامة التنفيذ (`execution-safety`) وبوابات المراحل

- قبل أي تعديل على أي مهمة، يجب اجتياز بوابات `G0` (السياق والنطاق)، `G1` (فحص `git status` وحماية التغييرات القائمة في `stitch_arabic_enterprise_o2c_system/*.md` وغيرها)، `G2` (ملكية الملفات)، و`G3` (تقييم المخاطر).
- **تقييم المخاطر العام للخطة:**
  - `P1` (`AppShell`, `GoRouter`, `SCR-001` Session Guard): **متوسط إلى مرتفع** (`2.40–2.80`) لتأثيره على جميع المسارات وحارس الجلسة. يتطلب مراجعة مستقلة (`G6`) لـ `P1-04` و`P1-03`.
  - `P2`–`P4` (تضمين وإعادة هيكلة الشاشات): **متوسط** (`2.00–2.40`) لأنها واجهات عرض وتنقل دون تعديل منطق الخادم، مع حساسية لالتزام `NFR-003` (الدقة العشرية) و`NFR-004` (منع إعادة المحاولة التلقائية) و`SoD`.
  - `P5` (الاختبارات والتوثيق): **منخفض** (`1.40`).

### 4.1 معايير اعتماد المراحل

| المرحلة | معايير الاعتماد الإلزامية | الدليل المطلوب |
| --- | --- | --- |
| `P1` | نجاح `flutter analyze` بلا أخطاء، عمل `AppShell` في 3 أوضاع (Expanded/Rail/Drawer)، تنقل `GoRouter` بين مسارات placeholder لجميع `UX-NAV-002..011`، واجتياز اختبار `SCR-001` | ناتج `flutter analyze`، اختبارات وحدة/ويدجت لـ `AppShell` و`GoRouter`، تقارير `ARD-P1-01..05` |
| `P2` | تضمين `SCR-010` (3 تبويبات)، `SCR-003` (مع Drawer الإنشاء)، و`SCR-004` دون أي `*Sidebar`/`*TopBar` مكرر، ونجاح التنقل المتبادل والاختبارات | تقارير `ARD-P2-01..03`، ناتج `flutter test` و`flutter analyze` |
| `P3` | تضمين `SCR-002`, `SCR-005`, `SCR-006`, `SCR-007`, `SCR-008` مع جميع إشعارات `GAP-*` ومودالات التأكيد وSoD، وربط المسارات المتبادلة | تقارير `ARD-P3-01..05`، ناتج `flutter test` و`flutter analyze` |
| `P4` | تضمين `SCR-009`, `SCR-011` مع تعطيل `AllocatePayment` (`GAP-009`) و`RejectReturn` (`GAP-008`) وإشعار `GAP-015` | تقارير `ARD-P4-01..02`، ناتج `flutter test` و`flutter analyze` |
| `P5` | نجاح `flutter test` بالكامل و`flutter analyze` بنسبة 0 أخطاء، تحقق التغطية لجميع `UX-NAV-001..011` في `RTL`/`LTR` و`Light`/`Dark` | تقارير `ARD-P5-01..03`، مخرجات الاختبارات النهائية |

### 4.2 سجل اعتماد المراحل

| المرحلة | الحالة | تاريخ التحقق | الأدلة والنتائج | النواقص/المخاطر |
| --- | --- | --- | --- | --- |
| `P1` | غير معتمدة | — | — | لم تُنفذ بوابة التحقق بعد |
| `P2` | معتمدة | 2026-12-11 | 24 اختبارًا ناجحًا؛ تحليل P2 بلا أخطاء أو تحذيرات | لا توجد نواقص ضمن نطاق P2 |
| `P3` | غير معتمدة | — | — | لم تُنفذ بوابة التحقق بعد |
| `P4` | غير معتمدة | — | — | لم تُنفذ بوابة التحقق بعد |
| `P5` | غير معتمدة | — | — | لم تُنفذ بوابة التحقق بعد |

### 4.3 سجل تغييرات الخطة

| المعرّف | التاريخ | التغيير وسببه | الأثر على النطاق/الاعتماديات/التوازي/المخاطر | الموافقة | الحالة |
| --- | --- | --- | --- | --- | --- |
| `CHG-001` | 2026-12-11 | إنشاء الخطة الأساسية وتقسيمها إلى 5 ملفات مراحل داخل `docs/plans/stitch_ui_integration/` | خط الأساس المعتمد | معتمد بطلب المستخدم | مطبق |
