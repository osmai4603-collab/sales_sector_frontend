# المرحلة `P3` — تضمين وإعادة هيكلة شاشات دورة المبيعات المشروطة (`Conditional O2C`: `SCR-002`, `SCR-005`..`SCR-008`)

- **الحالة:** `Approved / معتمدة`
- **تاريخ الاعتماد:** `2026-12-11`
- **التحقق:** اجتياز 18 اختبارًا، وتحليل مجلدات الشاشات الخمس وموجّه المسارات بلا أخطاء أو تحذيرات.

- **المرجع الرئيسي:** [`docs/stitch_ui_integration_impl_plan.md`](../../stitch_ui_integration_impl_plan.md)
- **المصادر المعمارية:** [`docs/ux/04-navigation-and-flows.md`](../../ux/04-navigation-and-flows.md)، [`docs/ux/05-screen-specifications.md`](../../ux/05-screen-specifications.md)

---

## تفاصيل المهام

### `P3-01` — تضمين وإعادة هيكلة شاشة العملاء (`SCR-002`)

1. **المشكلة التي تحلها:** ملف `flutter_ux_scr_002.dart` يكرر الـ Shell والألوان، ويحتاج إلى التكامل مع `AppShell` ومكونات `SalesConfirmDialog` و`SalesNoticeBanner` مع توضيح قيود `GAP-001`.
2. **الهدف الذي تحققه:** نقل `CustomersManagementScreen` إلى `lib/ui/screens/customers/customers_screen.dart` مع دعم البحث بـ UUID (`/customers` و`/customers/:id`)، ودرج إنشاء العميل، وتأكيد تغيير الحالة (`Active`/`Suspended`/`Blocked`).
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/customers/customers_screen.dart` + `widgets/create_customer_drawer.dart` + `widgets/customer_profile_card.dart`.
   - **لا يشمل:** استدعاءات `sales_api` الفعلية.
4. **خطوات التنفيذ:**
   1. تفكيك `flutter_ux_scr_002.dart` وإزالة `CustomersNavigationSidebar`, `CustomersTopUtilityBar`, و`CustomersPalette`.
   2. إضافة `SalesNoticeBanner` (`UX-CMP-008`) لتوضيح أن البحث بالمعرّف `UUID` فقط حتى إغلاق `GAP-001`.
   3. إبراز حالة أهلية الائتمان (`IsBillingDefault` في `Addresses[]`) وربط زر تغيير الحالة بـ `SalesConfirmDialog` تحذيري.
   4. ربط أزرار الخروج لإنشاء عرض سعر (`/quotations`) أو أمر بيع (`/orders`).
5. **الاعتماديات:** `P1` (اكتمال جميع مهامها واعتماد المرحلة).
6. **ملاحظة التوازي:** آمنة للتوازي مع `P3-02` و`P3-03`.
7. **معايير القبول:**
   - [x] تدعم الشاشة البحث بـ UUID، عرض بطاقة العميل، فتح درج الإنشاء، وحارس الخروج عند تعديل النموذج.
   - [x] يعرض تغيير الحالة إلى `Suspended`/`Blocked` مودال تأكيد `SalesConfirmDialog`.
   - [x] نجاح `flutter analyze lib/ui/screens/customers/`.

---

### `P3-02` — تضمين وإعادة هيكلة شاشة عروض الأسعار (`SCR-005`)

1. **المشكلة التي تحلها:** ملف `flutter_ux_scr_005.dart` يحتوي على Shell مكرر ويحتاج إلى عكس قيود `GAP-014` (`Send`, `Cancel`, `Convert to Order` غير متوفرة) و`GAP-001` بوضوح داخل `AppShell`.
2. **الهدف الذي تحققه:** بناء `QuotationsScreen` (`lib/ui/screens/quotations/quotations_screen.dart`) لإدارة إنشاء وتأكيد عروض الأسعار قبل `ValidUntil`.
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/quotations/quotations_screen.dart` ومكوناتها الفرعية.
   - **لا يشمل:** استدعاءات API الفعلية.
4. **خطوات التنفيذ:**
   1. إزالة الـ Shell والألوان المكررة من `flutter_ux_scr_005.dart` واستبدالها بـ `SalesThemeTokens` و`SalesMonetaryField`.
   2. عرض `SalesNoticeBanner` يوضح قيد `GAP-014` (تعطيل الإرسال والإلغاء والتحويل التلقائي لأمر بيع).
   3. التحقق من التاريخ الميلادي `ValidUntil >= IssueDate` (`UX-DEC-007`) ومعالجة حالة `Expired` (`409 ErrQuotationExpired`).
   4. ربط المسار `/quotations` ورابط الخروج إلى `/customers`.
5. **الاعتماديات:** `P1` (اكتمال جميع مهامها واعتماد المرحلة).
6. **ملاحظة التوازي:** آمنة للتوازي مع `P3-01` و`P3-03`.
7. **معايير القبول:**
   - [x] تظهر حالة عرض السعر (`Draft`, `Confirmed`, `Expired`) بوضوح مع تعطيل الإجراءات غير المدعومة (`GAP-014`).
   - [x] يعمل التحقق من التواريخ والسطور وحارس الخروج عند وجود مسودة غير محفوظة.
   - [x] نجاح `flutter analyze lib/ui/screens/quotations/`.

---

### `P3-03` — تضمين وإعادة هيكلة شاشة أوامر البيع والاعتمادات (`SCR-006`)

1. **المشكلة التي تحلها:** ملف `flutter_ux_scr_006.dart` (أكبر ملف: 3,507 أسطر) يكرر الـ Shell والألوان ويحتاج إلى هيكلة نظيفة تدعم أبعاد الحالة الأربعة، قواعد فصل المهام (`SoD`)، وحظر إعادة المحاولة التلقائية (`NFR-004`).
2. **الهدف الذي تحققه:** بناء `SalesOrdersScreen` (`lib/ui/screens/orders/sales_orders_screen.dart`) ومكوناتها الفرعية كمركز تنفيذي لـ O2C مرتبط بـ `SCR-007` و`SCR-008`.
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/orders/sales_orders_screen.dart` + تقسيم فرعي (`order_status_strip.dart`, `order_lines_table.dart`, `order_approvals_panel.dart`).
   - **لا يشمل:** تنفيذ `SCR-007` أو `SCR-008`.
4. **خطوات التنفيذ:**
   1. تقسيم `flutter_ux_scr_006.dart` وإزالة `SalesOrdersNavigationSidebar`, `SalesOrdersTopUtilityBar`, و`*Palette`.
   2. إبراز أبعاد الحالة الأربعة (`order_status`, `fulfillment_status`, `invoicing_status`, `payment_status`) و`version` و`invoicing_policy`.
   3. تطبيق قواعد الواجهة لـ `SoD` (تعطيل زر `ApproveOrder` مع توضيح السبب إذا كان `UserID == requested_by`)، وشارة `409 credit_blocked`، ومودال تأكيد الإلغاء غير القابل للعكس (`SalesConfirmDialog`).
   4. ربط أزرار الانتقال إلى تسجيل التسليم (`/deliveries/new?order_id=...`) والفوترة (`/invoices`).
5. **الاعتماديات:** `P1` (اكتمال جميع مهامها واعتماد المرحلة).
6. **ملاحظة التوازي:** آمنة للتوازي مع `P3-01` و`P3-02`؛ وتعتمد عليها `P3-04` و`P3-05` للربط المتبادل.
7. **معايير القبول:**
   - [x] تعرض الشاشة أبعاد الحالة الأربعة ولوحة الاعتمادات (`DISCOUNT`/`CREDIT`) مع منطق `SoD`.
   - [x] يعمل الانتقال إلى `/deliveries/new?order_id=<id>` و`/invoices` عبر `GoRouter`.
   - [x] نجاح `flutter analyze lib/ui/screens/orders/`.

---

### `P3-04` — تضمين وإعادة هيكلة شاشة تسجيل التسليم (`SCR-007`)

1. **المشكلة التي تحلها:** ملف `flutter_ux_scr_007.dart` يكرر الـ Shell ولا يستقبل `order_id` من مسار `GoRouter` (`/deliveries/new?order_id=`).
2. **الهدف الذي تحققه:** نقل `DeliveryRecordingScreen` إلى `lib/ui/screens/deliveries/delivery_recording_screen.dart` مع استقبال `orderId` اختياري من الـ URL وتطبيق التحقق من الكميات المتبقية ومودال عدم القابلية للعكس (`ErrDeliveryImmutable`).
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/deliveries/delivery_recording_screen.dart` ومكوناتها الفرعية.
   - **لا يشمل:** استدعاءات API الفعلية.
4. **خطوات التنفيذ:**
   1. إزالة الـ Shell والألوان المكررة من `flutter_ux_scr_007.dart`.
   2. تمرير `initialOrderId` من `GoRouterState.uri.queryParameters['order_id']`.
   3. التحقق محليًا من `0 < qty <= remaining` وربط الإرسال بمودال التأكيد غير القابل للعكس (`SalesConfirmDialog`).
   4. ربط الانتقال إلى `/orders` و`/invoices`.
5. **الاعتماديات:** `P1` (اعتماد المرحلة)، `P3-03`.
6. **ملاحظة التوازي:** آمنة للتوازي مع `P3-05`.
7. **معايير القبول:**
   - [x] يستقبل المسار `/deliveries/new?order_id=123` المعرّف ويعبئ الحقل تلقائيًا.
   - [x] يمنع إدخال كمية أكبر من المتبقي ويعرض مودال التأكيد قبل التسجيل.
   - [x] نجاح `flutter analyze lib/ui/screens/deliveries/`.

---

### `P3-05` — تضمين وإعادة هيكلة شاشة الفواتير وإشعارات التسوية (`SCR-008`)

1. **المشكلة التي تحلها:** ملف `flutter_ux_scr_008.dart` يكرر الـ Shell والألوان ويحتاج إلى دمج سلس مع `AppShell` وإبراز الفرق بين `COMMERCIAL_POSTED` و`AccountingStatus` غير المتزامن (`PENDING`/`POSTED`/`RECONCILIATION_REQUIRED`).
2. **الهدف الذي تحققه:** نقل `InvoicingNotesScreen` إلى `lib/ui/screens/invoicing/invoicing_screen.dart` مع دعم مسودة الفاتورة، الترحيل التجاري (`SoD`)، وإشعارات الدائن/المدين، والربط مع المدفوعات والمرتجعات.
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/invoicing/invoicing_screen.dart` ومكوناتها الفرعية.
   - **لا يشمل:** استدعاءات API الفعلية.
4. **خطوات التنفيذ:**
   1. إزالة الـ Shell والألوان المكررة من `flutter_ux_scr_008.dart`.
   2. استخدام `SalesStatusBadge` للتمييز الصريح بين الحالة التجارية وحالة المحاسبة غير المتزامنة (`UX-TRM-003`).
   3. تطبيق منطق `SoD` (`CreatedBy != auth.UserID`) لزر `ApproveAndPostInvoice` وحد مبلغ إشعار الدائن `<= invoice total`.
   4. ربط الانتقال إلى `/payments` (`SCR-009`) و`/returns` (`SCR-011`).
5. **الاعتماديات:** `P1` (اعتماد المرحلة)، `P3-03`.
6. **ملاحظة التوازي:** آمنة للتوازي مع `P3-04`؛ وتعتمد عليها `P4-01` و`P4-02`.
7. **معايير القبول:**
   - [x] تميز الشاشة بوضوح بين `COMMERCIAL_POSTED` و`AccountingStatus` وتطبق قواعد `SoD`.
   - [x] يعمل الانتقال إلى `/payments` و`/returns` عبر `GoRouter`.
   - [x] نجاح `flutter analyze lib/ui/screens/invoicing/`.

### التحقق من التنفيذ

- اجتازت اختبارات الشاشات وتكامل المسارات المستهدفة عبر Flutter CLI: `18 passed, 0 failed`.
- نجح تحليل مجلدات الشاشات الخمس وموجّه المسارات: `flutter analyze ...` دون أخطاء أو تحذيرات.
