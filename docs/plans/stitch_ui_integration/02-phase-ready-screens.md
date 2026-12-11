# المرحلة `P2` — تضمين وإعادة هيكلة الشاشات الجاهزة (`Ready Path`: `SCR-010`, `SCR-003`, `SCR-004`)

- **الحالة:** `Approved / معتمدة`
- **تاريخ الاعتماد:** `2026-12-11`
- **التحقق:** اجتياز 24 اختبارًا، وتحليل مجلدات P2 بلا أخطاء أو تحذيرات.

- **المرجع الرئيسي:** [`docs/stitch_ui_integration_impl_plan.md`](../../stitch_ui_integration_impl_plan.md)
- **المصادر المعمارية:** [`docs/ux/04-navigation-and-flows.md`](../../ux/04-navigation-and-flows.md) (`UX-JNY-001`, `UX-JNY-002`)، [`docs/ux/05-screen-specifications.md`](../../ux/05-screen-specifications.md)

---

## تفاصيل المهام

### `P2-01` — تضمين وإعادة هيكلة شاشة التقارير والعمليات (`SCR-010`)

1. **المشكلة التي تحلها:** شاشة `SCR-010` موزعة حاليًا على 3 ملفات مستقلة في Stitch (`flutter_ux_scr_001_ux_scr_010.dart` لملخص المبيعات، `flutter_ux_scr_010_1.dart` لمتأخرات التسليم، و`flutter_ux_scr_010_2.dart` لأعمار الديون)، وكل ملف يكرر `Scaffold` و`Sidebar` و`TopBar` و`Palette`.
2. **الهدف الذي تحققه:** دمج الملفات الثلاثة في شاشة واحدة `ReportsScreen` (`lib/ui/screens/reports/reports_screen.dart`) تعمل داخل `AppShell` وتحتوي على 3 تبويبات مترابطة مع query parameters (`?tab=summary|backlog|aging&from=&to=&page=&page_size=`).
3. **نطاق المهمة:**
   - **يشمل:**
     - `lib/ui/screens/reports/reports_screen.dart` (إطار التبويبات الثلاثة + شريط التحديث اليدوي + تنبيه حداثة الإسقاط غير المتزامن `NFR-005`).
     - `lib/ui/screens/reports/tabs/sales_summary_tab.dart` (من `flutter_ux_scr_001_ux_scr_010.dart` مع فلتر التاريخ الميلادي `from..to` ومنع `from > to`).
     - `lib/ui/screens/reports/tabs/fulfillment_backlog_tab.dart` (من `flutter_ux_scr_010_1.dart` — دون query params وفق `routes.go:499`).
     - `lib/ui/screens/reports/tabs/commercial_aging_tab.dart` (من `flutter_ux_scr_010_2.dart` — مع ترقيم `page` و`page_size <= 200`).
     - ربط مسار `/reports` في `app_router.dart` (عبر منسق الدمج).
   - **لا يشمل:** استدعاءات HTTP الفعلية لـ `sales_api` (تبقى النماذج جاهزة للربط مع طبقة `logic/data` لاحقًا).
4. **خطوات التنفيذ:**
   1. استخلاص مكونات المحتوى والبيانات من الملفات الثلاثة وإزالة `Scaffold`, `*Sidebar`, `*TopUtilityBar`, و`*Palette`.
   2. استبدال الألوان والمسافات بـ `SalesThemeTokens.of(context)` واستخدام `SalesNumericText` / `SalesStatusBadge`.
   3. ربط تغيير التبويب بتحديث URL query parameter (`?tab=...`) عبر `context.go`.
   4. تفعيل الروابط السريعة من التقارير إلى `SCR-003` (`/products`) و`SCR-006` (`/orders`).
5. **الاعتماديات:** `P1` (اكتمال جميع مهامها واعتماد المرحلة).
6. **ملاحظة التوازي:** ملفات `lib/ui/screens/reports/*` مستقلة تمامًا؛ تحديث `app_router.dart` يتم عبر مسؤول الدمج في `P2`.
7. **معايير القبول:**
   - [x] تعمل التبويبات الثلاثة (`summary`, `backlog`, `aging`) داخل `AppShell` واحد دون تكرار Sidebar.
   - [x] فتح `/reports?tab=aging` يفتح تبويب أعمار الديون مباشرة.
   - [x] يتحقق العميل من `from <= to` في ملخص المبيعات و`page_size <= 200` في أعمار الديون.
   - [x] نجاح `flutter analyze lib/ui/screens/reports/`.

---

### `P2-02` — تضمين وإعادة هيكلة شاشة كتالوج المنتجات (`SCR-003`)

1. **المشكلة التي تحلها:** كتالوج المنتجات مقسم في Stitch إلى ملفين (`flutter_ux_scr_003_1.dart` للجدول ولوحة التفاصيل، و`flutter_ux_scr_003_2.dart` لدرج إنشاء منتج)، وكلاهما يكرر الـ Shell.
2. **الهدف الذي تحققه:** توحيد الملفين في `ProductCatalogScreen` (`lib/ui/screens/catalog/product_catalog_screen.dart`) مع Slide-Over Drawer لإنشاء منتج (`create_product_drawer.dart`) ولوحة تفاصيل جانبية، ودعم المسار `/products` و`/products/:id`.
3. **نطاق المهمة:**
   - **يشمل:**
     - `lib/ui/screens/catalog/product_catalog_screen.dart` (جدول `Compact`/`Standard`، بحث محلي وفلترة `ItemType` بسبب `GAP-003`).
     - `lib/ui/screens/catalog/widgets/product_detail_panel.dart` (عرض `SKU`, `ItemRef`, `BaseUOMID`, `TaxCode` بعزل `LTR`).
     - `lib/ui/screens/catalog/widgets/create_product_drawer.dart` (من `flutter_ux_scr_003_2.dart` مع إشعار `GAP-002` الخاص بـ UOM والتحقق من إلزامية `TaxCode` عند `IsSellable == true` وحارس الخروج للمسودة).
   - **لا يشمل:** تعديل `app_router.dart` إلا عبر منسق الدمج.
4. **خطوات التنفيذ:**
   1. استخلاص الجدول والفلترة من `flutter_ux_scr_003_1.dart` وإزالة الـ Shell المكرر.
   2. استخلاص `CreateProductSlideOverDrawer` من `flutter_ux_scr_003_2.dart` وربطه بزر "إنشاء منتج" (يظهر/يفعّل وفق صلاحية `sales.modify`).
   3. ربط زر "فتح في حاسبة التسعير" للانتقال عبر `GoRouter` إلى `/pricing-simulator` (`SCR-004`).
   4. تطبيق `SalesThemeTokens` وعزل `dir="ltr"` لـ `SKU` و`BaseUOMID`.
5. **الاعتماديات:** `P1` (اكتمال جميع مهامها واعتماد المرحلة).
6. **ملاحظة التوازي:** تنفيذ متوازٍ آمن مع `P2-01` و`P2-03` في مجلد `lib/ui/screens/catalog/`.
7. **معايير القبول:**
   - [x] يعمل البحث والفلترة المحلية (`ItemType`) وحالات `Empty` و`No Results` مع زر إعادة الضبط.
   - [x] يفتح درج إنشاء المنتج داخل الشاشة نفسها دون شاشة مكررة، ويعرض إشعار `GAP-002`.
   - [x] يعمل الانتقال إلى `/pricing-simulator` من تفاصيل المنتج.
   - [x] نجاح `flutter analyze lib/ui/screens/catalog/`.

---

### `P2-03` — تضمين وإعادة هيكلة حاسبة التسعير (`SCR-004`)

1. **المشكلة التي تحلها:** شاشة `flutter_ux_scr_004.dart` (`PricingSimulatorScreen`) تحتوي على Shell مكرر وأنماط ألوان منفصلة، وتحتاج إلى الدمج مع `AppShell` واستخدام `SalesMonetaryField` الموحد.
2. **الهدف الذي تحققه:** نقل `PricingSimulatorScreen` إلى `lib/ui/screens/pricing/pricing_simulator_screen.dart` مع تخطيط العمودين المتجاوب (شبكة السطور + ملخص Breakdown مثبت) وشارة التحذير `RequiresDiscountApproval` وربطها بـ `SCR-005` و`SCR-006`.
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/pricing/pricing_simulator_screen.dart` ومكوناتها الفرعية (`pricing_line_grid.dart`, `pricing_summary_card.dart`).
   - **لا يشمل:** ربط `POST /api/v1/pricing/quotes` الفعلي (يُجهز للطبقة المنطقية).
4. **خطوات التنفيذ:**
   1. إزالة `*Sidebar`, `*TopUtilityBar`, `*Palette` من `flutter_ux_scr_004.dart`.
   2. استبدال حقول المبالغ بـ `SalesMonetaryField` لضمان الدقة العشرية (`CurrencyPlaces`, `NFR-003`) وعرض الأرقام بـ `SalesNumericText`.
   3. إظهار شارة التحذير الكهرمانية (`RequiresDiscountApproval`) بأيقونة + نص (`WCAG 1.4.1`).
   4. ربط أزرار الخروج للانتقال إلى `/quotations` (`SCR-005`) أو `/orders` (`SCR-006`).
5. **الاعتماديات:** `P1` (اكتمال جميع مهامها واعتماد المرحلة).
6. **ملاحظة التوازي:** تنفيذ متوازٍ آمن مع `P2-01` و`P2-02`.
7. **معايير القبول:**
   - [x] تعمل إضافة/حذف سطور التسعير وإعادة الضبط وتحديث الملخص دون أخطاء تخطيط على سطح المكتب والشاشات الأضيق.
   - [x] تظهر شارة `RequiresDiscountApproval` بوضوح عند تجاوز حد الخصم.
   - [x] يعمل الانتقال إلى `/quotations` و`/orders` عبر `GoRouter`.
   - [x] نجاح `flutter analyze lib/ui/screens/pricing/`.
