# المرحلة `P1` — البنية التحتية، `AppShell` الموحد، التوجيه `GoRouter`، وحارس الجلسة `SCR-001`

- **الحالة:** `Approved / معتمدة`
- **تاريخ الاعتماد:** `2026-12-11`
- **التحقق:** اجتياز 21 اختبارًا، وتحليل ملفات المرحلة بلا أخطاء أو تحذيرات.

- **المرجع الرئيسي:** [`docs/stitch_ui_integration_impl_plan.md`](../../stitch_ui_integration_impl_plan.md)
- **المصادر المعمارية:** [`docs/ux/03-information-architecture.md`](../../ux/03-information-architecture.md)، [`docs/ux/04-navigation-and-flows.md`](../../ux/04-navigation-and-flows.md)، [`docs/ux/05-screen-specifications.md`](../../ux/05-screen-specifications.md) (`UX-SCR-001`)

---

## تفاصيل المهام

### `P1-01` — توحيد رموز التصميم والثيم وإلغاء التكرار المولد

1. **المشكلة التي تحلها:** تحتوي ملفات Stitch الـ 14 على 14 نسخة متكررة من `*Palette`, `*Spacing`, `*Radii`, `*Typography` بألوان وأحجام متفرقة، بينما يمتلك المشروع بالفعل [`design_tokens.dart`](../../../lib/core/themes/design_tokens.dart) و[`sales_core_theme.dart`](../../../lib/core/themes/sales_core_theme.dart) و[`sales_widgets.dart`](../../../lib/core/widgets/sales_widgets.dart).
2. **الهدف الذي تحققه:** التأكد من تغطية `SalesThemeTokens` و`SalesCoreTheme` لجميع الأدوار اللونية والخطية والمسافات المستخدمة في شاشات Stitch (Light وDark وCompact)، وإضافة أي امتدادات ناقصة في `lib/core/themes/` دون كسر التوافق الحالي.
3. **نطاق المهمة:**
   - **يشمل:** مراجعة `design_tokens.dart` و`sales_core_theme.dart` مقابل `docs/ux/design.md` وملفات Stitch، وإضافة أي tokens مفقودة (مثل ألوان حالات `PENDING`/`RECONCILIATION_REQUIRED` أو ألوان الشريط الجانبي) إن لزم، مع الحفاظ على اختبارات `test/theme_test.dart`.
   - **لا يشمل:** تعديل شاشات Stitch نفسها أو بناء `AppShell`.
4. **خطوات التنفيذ:**
   1. فحص `lib/core/themes/design_tokens.dart` و`lib/core/themes/sales_core_theme.dart` ومقارنتهما بـ `AppPalette` و`SessionPalette` في ملفات Stitch.
   2. توحيد أي رموز دلالية ناقصة (إن وجدت) في `SalesColors` / `SalesLayout` / `SalesSpacing`.
   3. التحقق من عمل `SalesThemeTokens.of(context)` في وضعي `Light` و`Dark`.
   4. تشغيل `flutter test test/theme_test.dart` و`flutter analyze lib/core/themes/`.
5. **الاعتماديات:** لا شيء.
6. **معايير القبول:**
   - [x] توفر `SalesThemeTokens.of(context)` جميع الألوان والمسافات والأبعاد اللازمة للشاشات والـ Shell في وضعي `Light` و`Dark`.
   - [x] نجاح `flutter test test/theme_test.dart` دون أخطاء.
   - [x] نجاح `flutter analyze lib/core/themes/` بصفر تحذيرات أو أخطاء.

---

### `P1-02` — بناء `AppShell` الموحد والشريط الجانبي وشريط الأدوات العلوي

1. **المشكلة التي تحلها:** الشريط الجانبي (`*NavigationSidebar`) والشريط العلوي (`*TopUtilityBar`) مكرران 14 مرة داخل ملفات `stitch_arabic_enterprise_o2c_system/flutter_*.dart`، مما يمنع وجود حالة تنقل موحدة أو تبديل لغة/ثيم متسق أو تجاوب موحد عبر الشاشات.
2. **الهدف الذي تحققه:** إنشاء `AppShell` موحد (`lib/ui/layouts/app_shell.dart`) يطبق مواصفات `UX-SCR-001` و`UX-CMP-001` و`UX-IA-001..014` بدقة.
3. **نطاق المهمة:**
   - **يشمل:** إنشاء:
     - `lib/ui/layouts/navigation_items.dart`: تعريف المجموعات الأربع (`UX-IA-001`, `UX-IA-003`, `UX-IA-007`, `UX-IA-011`) والوجهات العشر (`UX-IA-002`, `004`, `005`, `006`, `008`, `009`, `010`, `012`, `013`, `014`) باللغتين `ar`/`en` وصلاحيات الظهور (`sales.read`, `sales.create`, `sales.modify`, `sales.approve`).
     - `lib/ui/layouts/app_sidebar.dart`: قائمة جانبية متجاوبة (Expanded `250px` عند `>= 1280px`، Icon Rail `64px` عند `1024–1279px`، وOff-Canvas Drawer عند `< 1024px`) مع إبراز المسار النشط.
     - `lib/ui/layouts/app_top_utility_bar.dart`: شريط بارتفاع `56px` يحتوي زر طي/فتح القائمة، شارة `TenantID`/`CompanyID`، مبدّل اللغة (`العربية`/`English`)، مبدّل المظهر (`Light`/`Dark`)، وقائمة المستخدم/الجلسة.
     - `lib/ui/layouts/app_shell.dart`: الغلاف الجامع الذي يلتف حول محتوى `GoRouter` (`child`) ويدمج `GlobalErrorAlertBanner` و`SessionExpiredModalOverlay` عند الحاجة.
   - **لا يشمل:** منطق التوجيه داخل `GoRouter` (في `P1-03`) أو منطق `401`/`5xx` الفعلي (في `P1-04`).
4. **خطوات التنفيذ:**
   1. استخلاص أفضل العناصر البصرية من `AppNavigationSidebar` و`AppTopUtilityBar` في `flutter_ux_scr_001_ux_scr_010.dart` و`flutter_ux_scr_001.dart`.
   2. استبدال كل `*Palette` و`*Spacing` بـ `SalesThemeTokens.of(context)` و`SalesLayout`.
   3. تطبيق دعم RTL/LTR الكامل (`Directional` margins/paddings و`SalesDirectionalIcon`).
   4. التأكد من استبعاد الوجهات غير المدعومة (`GAP-012` audit logs, `GAP-013` admin/DLQ) من القائمة الجانبية وفق `03-information-architecture.md`.
5. **الاعتماديات:** `P1-01`.
6. **معايير القبول:**
   - [x] يعرض `AppShell` المجموعات الأربع والوجهات العشر المطابقة لـ `03-information-architecture.md` باللغتين `ar` و`en`.
   - [x] يتبدل التخطيط تلقائيًا بين Expanded (`>= 1280px`) وRail (`1024–1279px`) وDrawer (`< 1024px`).
   - [x] لا يحتوي `lib/ui/layouts/` على أي ألوان أو مسافات صلبة خارج `SalesThemeTokens`.
   - [x] نجاح `flutter analyze lib/ui/layouts/`.

---

### `P1-03` — تفعيل نظام التوجيه `GoRouter` وربط مسارات `UX-NAV-001..011`

1. **المشكلة التي تحلها:** التطبيق الحالي يفتح `SalesHomeScreen` مباشرة دون مسارات URL أو دعم Deep Linking أو حارس نماذج غير محفوظة (`Dirty-Form Leave Guard`).
2. **الهدف الذي تحققه:** إعداد `GoRouter` (`lib/ui/routes/app_routes.dart` و`lib/ui/routes/app_router.dart`) باستخدام `ShellRoute` حول `AppShell` لجميع المسارات المحمية `UX-NAV-002..011`.
3. **نطاق المهمة:**
   - **يشمل:**
     - تعريف الثوابت والمسارات:
       - `/reports` (الافتراضي، مع `?tab=summary|backlog|aging&from=&to=&page=&page_size=`) -> `UX-NAV-002` (`SCR-010`)
       - `/customers` و`/customers/:id` -> `UX-NAV-003` (`SCR-002`)
       - `/products` و`/products/:id` -> `UX-NAV-004` (`SCR-003`)
       - `/pricing-simulator` -> `UX-NAV-005` (`SCR-004`)
       - `/quotations` -> `UX-NAV-006` (`SCR-005`)
       - `/orders` -> `UX-NAV-007` (`SCR-006`)
       - `/deliveries/new` (مع `?order_id=`) -> `UX-NAV-008` (`SCR-007`)
       - `/invoices` -> `UX-NAV-009` (`SCR-008`)
       - `/payments` -> `UX-NAV-010` (`SCR-009`)
       - `/returns` -> `UX-NAV-011` (`SCR-011`)
     - توفير آلية `DirtyFormGuard` (عبر `onExit` في `GoRoute` أو `PopScope`/Provider) لتحذير المستخدم قبل مغادرة نموذج مالي غير محفوظ.
     - ربط مسارات مؤقتة (`Placeholder` نظيفة) إلى أن تكتمل الشاشات في `P2`–`P4`.
   - **لا يشمل:** بناء محتوى الشاشات الـ 10 نفسها.
4. **خطوات التنفيذ:**
   1. إنشاء `lib/ui/routes/app_routes.dart` بثوابت المسارات وأسماء المسارات.
   2. إنشاء `lib/ui/routes/app_router.dart` مع `ShellRoute` يغلف `AppShell`.
   3. ربط `redirect` بالتحقق المبدئي من حالة الجلسة (`SessionScopeGuard` في `P1-04`).
   4. إضافة دعم استخراج Query Parameters (`tab`, `from`, `to`, `order_id`).
5. **الاعتماديات:** `P1-02`.
6. **ملاحظة التوازي:** تتقاطع هذه المهمة مع `P1-04` عند واجهة `SessionScopeGuard`؛ يجب تثبيت توقيع `SessionScopeGuard` و`redirect` قبل بدء التنفيذ المتوازي.
7. **معايير القبول:**
   - [x] تغطي شجرة `GoRouter` جميع المسارات `UX-NAV-002`..`UX-NAV-011` وتعيد التوجيه من `/` إلى `/reports`.
   - [x] تعمل روابط `AppSidebar` للانتقال بين جميع المسارات مع تحديث المسار النشط في الـ URL والـ Sidebar.
   - [x] يدعم `onExit` في المسارات ذات النماذج منع الخروج العرضي عند وجود تعديلات غير محفوظة.
   - [x] نجاح `flutter analyze lib/ui/routes/`.

---

### `P1-04` — تضمين حارس الجلسة والنطاق `SCR-001` وإدارة أخطاء `401/403/5xx`

1. **المشكلة التي تحلها:** شاشة `flutter_ux_scr_001.dart` تحتوي على مكونات حيوية (`SessionExpiredModalOverlay`, `GlobalErrorAlertBanner` مع نسخ `correlation_id`) لكنها معزولة ولا تتفاعل مع `SessionController` الموجود في `lib/core/network/session_controller.dart`.
2. **الهدف الذي تحققه:** استخلاص مكونات `SCR-001` وربطها بـ `SessionController` و`AppShell` لتطبيق `UX-DEC-004` (إعادة مصادقة OIDC/IdP عبر Modal مع الحفاظ على الحالة بالذاكرة) و`UX-DEC-005` (عدم تخزين المسودات في local storage).
3. **نطاق المهمة:**
   - **يشمل:**
     - `lib/ui/widgets/global_error_banner.dart` (`UX-CMP-006`): عرض أخطاء `403` (RBAC/SoD) و`5xx` مع زر نسخ `correlation_id` ورسالة غير تقنية.
     - `lib/ui/widgets/session_expired_modal.dart`: مودال انتهاء الجلسة (`401`) مع الحفاظ على الشجرة الحالية في الذاكرة واستئنافها بعد `SessionEvent.restored`.
     - `lib/ui/layouts/session_scope_guard.dart`: الاستماع إلى `SessionController.stream` وإدارة حالة الجلسة والنطاق (`TenantID`, `CompanyID`, `UserID`, `Roles`).
   - **لا يشمل:** تعديل `lib/core/network/interceptors/` إلا إذا لزم تمرير `correlation_id` (يُنسق مسبقًا).
4. **خطوات التنفيذ:**
   1. قراءة `flutter_ux_scr_001.dart` واستخلاص `GlobalErrorAlertBanner` و`SessionExpiredModalOverlay` مع استبدال `*Palette` بـ `SalesThemeTokens`.
   2. ربط `SessionScopeGuard` بـ `sl<SessionController>()` لعرض `SessionExpiredModalOverlay` فور استقبال `SessionEvent.expired`.
   3. توفير آلية عرض/إخفاء `GlobalErrorAlertBanner` على مستوى `AppShell`.
   4. كتابة اختبار ويدجت يتحقق من ظهور المودال عند `SessionEvent.expired` واختفائه عند `SessionEvent.restored` دون فقدان حالة الحقول في الذاكرة.
5. **الاعتماديات:** `P1-01`، `P1-02`.
6. **ملاحظة التوازي:** يمكن تنفيذها بالتوازي مع `P1-03` بعد تثبيت واجهة `SessionScopeGuard`. تتطلب مراجعة مستقلة (`G6`) لأنها تمس المصادقة والوصول.
7. **معايير القبول:**
   - [x] إطلاق `SessionEvent.expired` يعرض `SessionExpiredModalOverlay` فوق `AppShell` دون تدمير حالة الشاشة المفتوحة.
   - [x] يعرض `GlobalErrorAlertBanner` رمز `correlation_id` مع زر نسخ يعمل فعليًا.
   - [x] لا تُحفظ أي مسودات نماذج في `SharedPreferences` التزامًا بـ `UX-DEC-005`.
   - [x] اجتياز اختبار الويدجت الخاص بـ `SCR-001` و`flutter analyze`.

---

### `P1-05` — تحديث `SalesApp` وربط `MaterialApp.router`

1. **المشكلة التي تحلها:** يستخدم [`lib/app/sales_app.dart`](../../../lib/app/sales_app.dart) حاليًا `MaterialApp(home: SalesHomeScreen(...))` ولا يدعم `GoRouter` أو تمرير حالة اللغة والمظهر إلى `AppShell`.
2. **الهدف الذي تحققه:** تحويل `SalesApp` إلى `MaterialApp.router` مع مزامنة `Locale` (`ar`/`en`) و`ThemeMode` (`light`/`dark`/`system`) مع `AppShell` والاحتفاظ بالاختبارات الحالية.
3. **نطاق المهمة:**
   - **يشمل:** تحديث `lib/app/sales_app.dart` لاستخدام `routerConfig`, تمرير callbacks تغيير اللغة والمظهر عبر `AppShell` أو Inherited/Provider controller، وأرشفة أو تحويل `SalesHomeScreen` إلى شاشة مساعدة/مرجعية اختيارية إن لزم.
   - **لا يشمل:** تعديل `lib/main.dart` أو `lib/core/di/injection.dart` إلا لتسجيل `AppRouter` إذا لزم.
4. **خطوات التنفيذ:**
   1. إنشاء `AppUiStateController` (أو `ChangeNotifier`) لإدارة `Locale` و`ThemeMode` وحفظ `ThemeMode` في `SharedPreferences` كما في `SalesApp` الحالية.
   2. تحديث `SalesApp.build` لاستخدام `MaterialApp.router(routerConfig: ...)`.
   3. التحقق من تمرير `locale`, `supportedLocales`, `localizationsDelegates`, `theme`, `darkTheme`, `themeMode` بشكل مطابق للوضع الحالي.
   4. تشغيل `flutter test test/widget_test.dart` وتحديثه إذا كان يختبر `SalesHomeScreen` القديمة.
5. **الاعتماديات:** `P1-03`، `P1-04`.
6. **معايير القبول:**
   - [x] يقلع التطبيق عبر `MaterialApp.router` ويعرض `/reports` داخل `AppShell` الموحد.
   - [x] تبديل اللغة (`ar` <-> `en`) يغير اتجاه الواجهة (`RTL` <-> `LTR`) وتسميات `AppShell` فورًا.
   - [x] تبديل المظهر (`Light` <-> `Dark`) يغير الثيم ويحفظ التفضيل في `SharedPreferences`.
   - [x] نجاح `flutter analyze` و`flutter test`.
