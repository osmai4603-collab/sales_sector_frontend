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
- **حالة الخطة الرئيسية:** معتمدة بالكامل بطلب المستخدم في 2026-12-11 بعد إغلاق المراحل `P1`..`P5`.
- **اعتماد P1:** معتمدة في 2026-12-11 بعد اجتياز الاختبارات والتحليل المرحلي.
- **اعتماد P3:** معتمدة في 2026-12-11 بعد اجتياز 18 اختبارًا والتحليل المرحلي.
- **اعتماد P4:** معتمدة في 2026-12-11 بعد نجاح 53 اختبارًا و`flutter analyze` على ملفات المرحلة وموجّه التطبيق دون ملاحظات.
- **اعتماد P5:** معتمدة في 2026-12-11 بعد نجاح 58 اختبارًا، والتحليل بلا أخطاء أو تحذيرات، والتحقق من التتبع المعماري.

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
| `P1-01` | `P1` | معتمدة | لا شيء | مكتملة ومتحققة | [ARD-P1-01](ard/ARD-P1-01.md) |
| `P1-02` | `P1` | معتمدة | `P1-01` | مكتملة ومتحققة | [ARD-P1-02](ard/ARD-P1-02.md) |
| `P1-03` | `P1` | معتمدة | `P1-02` | مكتملة ومتحققة | [ARD-P1-03](ard/ARD-P1-03.md) |
| `P1-04` | `P1` | معتمدة | `P1-01`، `P1-02` | مكتملة ومتحققة | [ARD-P1-04](ard/ARD-P1-04.md) |
| `P1-05` | `P1` | معتمدة | `P1-03`، `P1-04` | مكتملة ومتحققة | [ARD-P1-05](ard/ARD-P1-05.md) |
| `P2-01` | `P2` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | [ARD-P2-01](ard/ARD-P2-01.md) |
| `P2-02` | `P2` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | [ARD-P2-02](ard/ARD-P2-02.md) |
| `P2-03` | `P2` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | [ARD-P2-03](ard/ARD-P2-03.md) |
| `P3-01` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | [ARD-P3-01](ard/ARD-P3-01.md) |
| `P3-02` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | [ARD-P3-02](ard/ARD-P3-02.md) |
| `P3-03` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة | [ARD-P3-03](ard/ARD-P3-03.md) |
| `P3-04` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-03` | مكتملة ومتحققة | [ARD-P3-04](ard/ARD-P3-04.md) |
| `P3-05` | `P3` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-03` | مكتملة ومتحققة | [ARD-P3-05](ard/ARD-P3-05.md) |
| `P4-01` | `P4` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-05` | مكتملة ومتحققة | [ARD-P4-01](ard/ARD-P4-01.md) |
| `P4-02` | `P4` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة)، `P3-05` | مكتملة ومتحققة | [ARD-P4-02](ard/ARD-P4-02.md) |
| `P5-01` | `P5` | معتمدة | `P2`، `P3`، `P4` (اكتمال جميع مهامها واعتماد المراحل) | مكتملة ومتحققة | [ARD-P5-01](ard/ARD-P5-01.md) |
| `P5-02` | `P5` | معتمدة | `P5-01` | مكتملة ومتحققة | [ARD-P5-02](ard/ARD-P5-02.md) |
| `P5-03` | `P5` | معتمدة | `P5-02` | مكتملة ومتحققة | [ARD-P5-03](ard/ARD-P5-03.md) |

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
| `F` | إعداد اختبارات التوجيه (`P5-01`) واختبارات smoke للشاشات (`P5-02`) | تتطلبان استقرار شاشات `P2`–`P4`؛ اعتماد `P5-02` الرسمي يظل بعد `P5-01` | ملفات الاختبار مستقلة؛ لا تعديل متزامن على `AppShell` أو `app_router.dart` | `CONDITIONAL` (يمكن إعداد كل حزمة اختبارات بالتوازي؛ تشغيل بوابة `P5-02` بعد اكتمال واختبار `P5-01`) |
| `G` | تقرير التتبع المعماري (`P5-03`) وتجميع أدلة التحليل والاختبارات | تقرير التتبع يعتمد على حسم قائمة الشاشات؛ الاعتماد الرسمي لـ`P5-03` بعد `P5-02` | ملفات التقارير مستقلة عن الاختبارات؛ تحديث سجل الاعتماد في الخطة ملف مشترك | `CONDITIONAL` (صياغة مصفوفة التتبع وتقارير ARD متوازية في ملفات مستقلة؛ تحديث سجل الحالة بواسطة منسق واحد بعد نتائج البوابة) |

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
| `P1` | معتمدة | 2026-12-11 | مهام P1-01..05 مكتملة؛ اختبار SCR-001 قائم؛ اختبارات P5 تثبت الأوضاع الثلاثة والتنقل والاحتفاظ بالحالة | لا توجد نواقص ضمن النطاق |
| `P2` | معتمدة | 2026-12-11 | 24 اختبارًا ناجحًا؛ تحليل P2 بلا أخطاء أو تحذيرات | لا توجد نواقص ضمن نطاق P2 |
| `P3` | معتمدة | 2026-12-11 | سجل P3 يوثق نجاح 18 اختبارًا؛ الاختبار الشامل الحالي يغطي الشاشات والروابط المتبادلة | لا توجد نواقص ضمن النطاق |
| `P4` | معتمدة | 2026-12-11 | 53 اختبارًا ناجحًا؛ تحليل ملفات المرحلة وموجّه التطبيق بلا ملاحظات؛ تقارير `ARD-P4-01..02`. تحليل المستودع الكامل أظهر 7 ملاحظات معلوماتية خارج نطاق P4 | لا توجد نواقص ضمن نطاق P4 |
| `P5` | معتمدة | 2026-12-11 | 58 اختبارًا ناجحًا؛ التحليل بلا أخطاء أو تحذيرات (7 ملاحظات `info` سابقة فقط)؛ تقارير `ARD-P5-01..03` ومصفوفة التتبع مكتملة | لا توجد نواقص ضمن نطاق P5 |

### 4.3 مصفوفة التتبع المعماري النهائية

| المصدر التصميمي | الشاشة / `UX-SCR` | التنفيذ النهائي | `UX-NAV` / المسار |
| --- | --- | --- | --- |
| `flutter_ux_scr_001.dart` | `UX-SCR-001` حارس الجلسة والنطاق | `lib/ui/layouts/session_scope_guard.dart`، `lib/ui/widgets/session_expired_modal.dart`، `lib/ui/widgets/global_error_banner.dart` | `UX-NAV-001` — يغلف المسارات المحمية |
| `flutter_ux_scr_001_ux_scr_010.dart`، `flutter_ux_scr_010_1.dart`، `flutter_ux_scr_010_2.dart` | `UX-SCR-010` التقارير والعمليات | `lib/ui/screens/reports/reports_screen.dart` و`lib/ui/screens/reports/tabs/*` | `UX-NAV-002` — `/reports` |
| `flutter_ux_scr_002.dart` | `UX-SCR-002` العملاء | `lib/ui/screens/customers/customers_screen.dart` و`lib/ui/screens/customers/widgets/*` | `UX-NAV-003` — `/customers`، `/customers/:id` |
| `flutter_ux_scr_003_1.dart`، `flutter_ux_scr_003_2.dart` | `UX-SCR-003` كتالوج المنتجات | `lib/ui/screens/catalog/product_catalog_screen.dart` و`lib/ui/screens/catalog/widgets/*` | `UX-NAV-004` — `/products`، `/products/:id` |
| `flutter_ux_scr_004.dart` | `UX-SCR-004` حاسبة التسعير | `lib/ui/screens/pricing/pricing_simulator_screen.dart` وملفات `pricing/` الفرعية | `UX-NAV-005` — `/pricing-simulator` |
| `flutter_ux_scr_005.dart` | `UX-SCR-005` عروض الأسعار | `lib/ui/screens/quotations/quotations_screen.dart` | `UX-NAV-006` — `/quotations` |
| `flutter_ux_scr_006.dart` | `UX-SCR-006` أوامر البيع والاعتمادات | `lib/ui/screens/orders/sales_orders_screen.dart` وملفات `orders/` الفرعية | `UX-NAV-007` — `/orders` |
| `flutter_ux_scr_007.dart` | `UX-SCR-007` تسجيل التسليم | `lib/ui/screens/deliveries/delivery_recording_screen.dart` | `UX-NAV-008` — `/deliveries/new` |
| `flutter_ux_scr_008.dart` | `UX-SCR-008` الفواتير وإشعارات التسوية | `lib/ui/screens/invoicing/invoicing_screen.dart` | `UX-NAV-009` — `/invoices` |
| `flutter_ux_scr_009.dart` | `UX-SCR-009` المدفوعات والاسترداد | `lib/ui/screens/payments/payments_screen.dart` وملفات `payments/` الفرعية | `UX-NAV-010` — `/payments` |
| `flutter_ux_scr_011.dart` | `UX-SCR-011` مرتجعات المبيعات | `lib/ui/screens/returns/sales_returns_screen.dart` وملفات `returns/` الفرعية | `UX-NAV-011` — `/returns` |

تم فحص `lib/` و`test/` ولم يُعثر على اعتماد أو استيراد من `stitch_arabic_enterprise_o2c_system/`. ملفات Stitch باقية في مكانها كمرجع تصميمي؛ لم تُؤرشف أو تُحذف.

### 4.4 سجل تغييرات الخطة

| المعرّف | التاريخ | التغيير وسببه | الأثر على النطاق/الاعتماديات/التوازي/المخاطر | الموافقة | الحالة |
| --- | --- | --- | --- | --- | --- |
| `CHG-001` | 2026-12-11 | إنشاء الخطة الأساسية وتقسيمها إلى 5 ملفات مراحل داخل `docs/plans/stitch_ui_integration/` | خط الأساس المعتمد | معتمد بطلب المستخدم | مطبق |
| `CHG-002` | 2026-12-11 | اعتماد المرحلة `P4` بعد تضمين شاشتي المدفوعات والمرتجعات وربط مساراتهما | لا تغيير في الاعتماديات؛ تنفيذ `P4-01` و`P4-02` بالتوازي وربط المسارات مركزيًا | معتمد بطلب المستخدم | مطبق |
| `CHG-003` | 2026-12-11 | إغلاق `P5`، استكمال تقارير ARD ومصفوفة التتبع، وتوحيد سجل اعتماد المراحل | أضيفت اختبارات التكامل؛ إصلاح تخطيط تقارير الهاتف؛ لا حذف لمصادر Stitch | معتمد بطلب المستخدم | مطبق |
| `CHG-004` | 2026-12-11 | الاعتماد الصريح للمرحلة `P5` والخطة الرئيسية كاملة بعد اكتمال بوابات التحقق للمراحل `P1`..`P5` | اعتماد توثيقي نهائي؛ لا يغيّر نتائج التحليل أو الملاحظات المسجلة | معتمد صراحة بطلب المستخدم | مطبق |
