# المرحلة `P3` — التكامل التجاري لشاشات الأعمال (دورة Order-to-Cash)

> [!NOTE]
> **حالة الوثيقة:** مؤرشفة (`Archived`) | **تاريخ الأرشفة:** 2026-12-17
> **السبب:** أصبحت تفاصيل مرحلة P3 جزءًا من الخطة المعتمدة والمغلقة.

- **الخطة الأم:** [frontend_production_integration_impl_plan.md](frontend_production_integration_impl_plan.md)
- **اعتمادية المرحلة:** اكتمال جميع مهام `P2` واعتماد المرحلة `P2` رسميًا في سجل اعتماد المراحل.
- **المهام:** `P3-01` .. `P3-10`
- **قاعدة إلزامية على جميع مهام `P3`:**
  1. استبدال كل البيانات التجريبية الثابتة (`sample` / `_sample*`) ببيانات حقيقية عبر الـ Controller و`lib/repositories/`.
  2. تطبيق حالات `Loading / Error / Empty / Success` ومنع النقر المزدوج وإظهار `correlation_id` عند الأخطاء الخادمية.
  3. استخدام `DecimalMoney` و`CurrencyPlaces` (بدون `double` في أي حساب أو حقل مالي) والالتزام بعزل الأرقام RTL/LTR وقيود الصلاحيات/SoD.

---

## `P3-01` — تكامل وحدة العملاء (`Customers`)

- **المشكلة التي تحلها:** اعتماد [`customers_screen.dart`](../../../lib/ui/screens/customers/customers_screen.dart) على `_sampleCustomers` وتحديث الحالة محليًا دون حفظ أو استرجاع من الخادم.
- **الهدف الذي تحققه:** ربط شاشة العملاء بـ `CustomersController` و`CustomersRepository` للبحث والعرض والإنشاء والتعديل وإدارة حالة الائتمان.
- **نطاق المهمة:** يشمل `lib/ui/screens/customers/` واختبارات الشاشة المرتبطة بها؛ ولا يشمل تعديل `CustomersRepository` إلا عند وجود فجوة موثقة.
- **خطوات التنفيذ:**
  1. حقن `CustomersController` في `CustomersScreen` وإزالة `_sampleCustomers` من مسار التشغيل.
  2. ربط البحث والتصفية والترقيم وتفاصيل العميل وإنشاء/تعديل العميل باستدعاءات الخادم.
  3. عرض حدود الائتمان والرصيد باستخدام `DecimalMoney` و`CurrencyPlaces`.
  4. تحديث اختبارات Widget للشاشة لتعمل مع `FakeCustomersRepository` / `CustomersController`.
- **الاعتماديات:** `P2` (اكتمال جميع مهامها واعتماد المرحلة).
- **معايير القبول:**
  - [ ] خلو `lib/ui/screens/customers/` من `_sampleCustomers` وأي بيانات ثابتة.
  - [ ] نجاح عمليات القائمة والتفاصيل والإنشاء والتعديل عبر `CustomersController` مع حالات Loading/Error/Empty.
  - [ ] نجاح اختبارات الشاشة و`flutter analyze`.
- **ملاحظة التوازي:** متوازية ضمن `G-P3-A` مع `P3-02`؛ لا تعدّل `app_router.dart` دون تنسيق.

---

### `P3-02` — تكامل كتالوج المنتجات (`Product Catalog`)

- **المشكلة التي تحلها:** اعتماد شاشة الكتالوج في `lib/ui/screens/catalog/` على بيانات ثابتة وعدم جلب الأصناف والأسعار والمخزون المتاح من الخادم.
- **الهدف الذي تحققه:** ربط شاشة الكتالوج بـ `CatalogController` و`CatalogRepository` للعرض والبحث والتصفية وإدارة بيانات الصنف.
- **نطاق المهمة:** يشمل `lib/ui/screens/catalog/` واختباراتها.
- **خطوات التنفيذ:**
  1. ربط `CatalogScreen` بـ `CatalogController` وإزالة البيانات الثابتة.
  2. ربط البحث والتصفية وعرض تفاصيل الصنف والوحدات والضرائب بالبيانات الفعلية.
  3. عرض الأسعار باستخدام `DecimalMoney` و`CurrencyPlaces`.
  4. تحديث اختبارات الشاشة.
- **الاعتماديات:** `P2` (اكتمال جميع مهامها واعتماد المرحلة).
- **معايير القبول:**
  - [x] إزالة جميع البيانات الثابتة من `lib/ui/screens/catalog/`.
  - [x] عرض المنتجات وتفاصيلها وتصفيتها عبر `CatalogController`، ونجاح الاختبارات و`flutter analyze`.
- **ملاحظة التوازي:** متوازية ضمن `G-P3-A` مع `P3-01`.

---

### `P3-03` — تكامل محاكي التسعير وقواعد السعر (`Pricing`)

- **المشكلة التي تحلها:** إجراء حسابات التسعير في [`pricing_line_grid.dart`](../../../lib/ui/screens/pricing/pricing_line_grid.dart) و`PricingSimulatorScreen` باستخدام `double` محلي (`net * 0.05`) و`decimalPlaces: 2` ثابت، دون استدعاء محرك التسعير الخلفي.
- **الهدف الذي تحققه:** ربط التسعير بـ `PricingController` و`PricingRepository`، واستخدام `DecimalMoney` و`CurrencyPlaces` مع إسناد الحساب النهائي المعتمد إلى الخادم.
- **نطاق المهمة:** يشمل `lib/ui/screens/pricing/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة حسابات `double` و`0.05` الثابتة واستبدالها بحسابات `DecimalMoney` المبدئية مع جلب التسعير والضريبة والخصم المعتمد من `PricingRepository`.
  2. استبدال `decimalPlaces: 2` الثابتة في `PricingLineGrid` بالاشتقاق من `CurrencyPlaces` لعملة المستند.
  3. ربط اختيار العميل والصنف ببيانات `Customers` و`Catalog` الفعلية.
  4. تحديث اختبارات التسعير والتحقق من عدم وجود فروق تقريب.
- **الاعتماديات:** `P3-01`، `P3-02`.
- **معايير القبول:**
  - [x] عدم وجود أي `double` أو نسبة ضريبة ثابتة غير معتمدة في `lib/ui/screens/pricing/`.
  - [x] اشتقاق المنازل العشرية من العملة، واعتماد الحساب النهائي من الخادم عبر `PricingController`.
  - [x] نجاح اختبارات التسعير و`flutter analyze`.

---

### `P3-04` — تكامل عروض الأسعار (`Quotations`)

- **المشكلة التي تحلها:** اعتماد [`quotations_screen.dart`](../../../lib/ui/screens/quotations/quotations_screen.dart) على `_sampleQuotations()` وقيمة `decimalPlaces: 3` الثابتة، وعدم تنفيذ دورة العرض (إنشاء، إرسال، قبول/رفض، تحويل لأمر بيع) عبر الخادم.
- **الهدف الذي تحققه:** ربط شاشة عروض الأسعار بـ `QuotationsController` و`QuotationsRepository` وتطبيق قواعد الصلاحيات والعملة الفعلية.
- **نطاق المهمة:** يشمل `lib/ui/screens/quotations/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة `_sampleQuotations()` والنماذج المحلية المؤقتة وربط الشاشة بـ `QuotationsController`.
  2. استبدال `decimalPlaces: 3` الثابتة بـ `CurrencyPlaces.placesFor(currency)`.
  3. تنفيذ إنشاء العرض، تعديل بنوده، إرساله، وتحويله إلى أمر بيع مع معالجة أخطاء `409`/`422`.
  4. تحديث اختبارات الشاشة.
- **الاعتماديات:** `P3-03`.
- **معايير القبول:**
  - [x] خلو `lib/ui/screens/quotations/` من `_sampleQuotations()` وأي بيانات ثابتة.
  - [x] نجاح دورة العرض والتحويل لأمر بيع عبر الخادم (Mock/Fake Repository في الاختبار)، ونجاح الاختبارات.

---

### `P3-05` — تكامل أوامر البيع والاعتمادات وفصل الواجبات (`Sales Orders & Approvals`)

- **المشكلة التي تحلها:** اعتماد [`sales_orders_screen.dart`](../../../lib/ui/screens/orders/sales_orders_screen.dart) و[`order_models.dart`](../../../lib/ui/screens/orders/order_models.dart) على `SalesOrderData.sample()` و`double`، وعدم ربط اعتمادات الائتمان وفصل الواجبات (SoD) بالخادم.
- **الهدف الذي تحققه:** ربط دورة أمر البيع الكاملة (إنشاء، تأكيد، طلب اعتماد، اعتماد/رفض، إلغاء) بـ `OrdersController` و`OrdersRepository` مع إنفاذ قيود SoD وتجاوز حد الائتمان القادمة من الخادم.
- **نطاق المهمة:** يشمل `lib/ui/screens/orders/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة `SalesOrderData.sample()` وربط الشاشة بـ `OrdersController` و`OrdersViewModel` الدقيق عشريًا.
  2. عرض حالات أمر البيع منفصلة عن حالات التنفيذ والفوترة والدفع كما في التصميم المعتمد.
  3. ربط إجراءات الاعتماد والرفض والإلغاء بمفاتيح `Idempotency` وحوار التأكيد `SalesConfirmDialog` ومعالجة أخطاء SoD/الائتمان (`403`/`422`).
  4. تحديث اختبارات الشاشة واختبارات SoD.
- **الاعتماديات:** `P3-04`.
- **معايير القبول:**
  - [x] إزالة `SalesOrderData.sample()` من مسار الإنتاج.
  - [x] تنفيذ أوامر الإنشاء والتأكيد والاعتماد والإلغاء عبر `OrdersController` مع عرض أخطاء SoD/الائتمان بوضوح.
  - [x] نجاح الاختبارات و`flutter analyze`.

---

### `P3-06` — تكامل التسليم والتنفيذ (`Deliveries / Fulfillment`)

- **المشكلة التي تحلها:** اعتماد [`delivery_recording_screen.dart`](../../../lib/ui/screens/deliveries/delivery_recording_screen.dart) على `DeliveryOrderData.sample()` وعدم إرسال تسجيل التسليم الفعلي إلى الخادم.
- **الهدف الذي تحققه:** ربط شاشة التسليم بـ `FulfillmentController` و`FulfillmentRepository` لتسجيل التسليم الكلي والجزئي وتحديث حالة تنفيذ الأمر من الخادم.
- **نطاق المهمة:** يشمل `lib/ui/screens/deliveries/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة `DeliveryOrderData.sample()` وربط الشاشة بـ `FulfillmentController`.
  2. جلب بنود أمر البيع القابلة للتسليم والتحقق من الكميات المتبقية قبل الإرسال.
  3. إرسال أمر التسليم مع `Idempotency-Key` ومعالجة تضارب الكميات أو الحالة (`409`/`422`).
  4. تحديث اختبارات الشاشة.
- **الاعتماديات:** `P3-05`.
- **معايير القبول:**
  - [x] إزالة `DeliveryOrderData.sample()` من `lib/ui/screens/deliveries/`.
  - [x] نجاح تسجيل التسليم الكلي والجزئي عبر `FulfillmentController`، ونجاح الاختبارات.

---

### `P3-07` — تكامل الفوترة والإشعارات (`Invoicing`)

- **المشكلة التي تحلها:** اعتماد [`invoicing_screen.dart`](../../../lib/ui/screens/invoicing/invoicing_screen.dart) على `SalesInvoice.samples()` و`double`، وعدم إصدار أو ترحيل الفواتير عبر الخادم.
- **الهدف الذي تحققه:** ربط الفوترة بـ `InvoicingController` و`InvoicingRepository` لإصدار الفواتير من الأوامر/التسليمات وعرض الإجماليات والضرائب بدقة عشرية.
- **نطاق المهمة:** يشمل `lib/ui/screens/invoicing/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة `SalesInvoice.samples()` واستبدال `double` بـ `DecimalMoney`.
  2. ربط قائمة الفواتير، تفاصيل الفاتورة، الإصدار، والاعتماد/الترحيل بـ `InvoicingController`.
  3. عرض حالة الفاتورة والرصيد المتبقي للتحصيل بدقة `CurrencyPlaces`.
  4. تحديث اختبارات الشاشة.
- **الاعتماديات:** `P3-05`، `P3-06`.
- **معايير القبول:**
  - [x] خلو `lib/ui/screens/invoicing/` من `SalesInvoice.samples()` و`double` المالي.
  - [x] نجاح عمليات الإصدار والترحيل والعرض عبر `InvoicingController`، ونجاح الاختبارات.

---

### `P3-08` — تكامل المدفوعات والاستردادات (`Payments & Refunds`)

- **المشكلة التي تحلها:** قيام [`payments_screen.dart`](../../../lib/ui/screens/payments/payments_screen.dart) بتحديث قائمة `_samplePayments` محليًا عبر `setState` داخل `_recordPayment()` دون استدعاء `PaymentsRepository` أو `SalesClient.payments.record()`.
- **الهدف الذي تحققه:** ربط تسجيل المدفوعات وتخصيصها على الفواتير وعمليات الاسترداد بـ `PaymentsController` و`PaymentsRepository` مع حماية كاملة ضد التكرار والضغط المزدوج.
- **نطاق المهمة:** يشمل `lib/ui/screens/payments/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة `_samplePayments` و`sample-key-*` و`double` من نماذج المدفوعات.
  2. ربط `_recordPayment()` وعمليات التخصيص والاسترداد بـ `PaymentsController` مع تمرير `Idempotency-Key` فريد لكل محاولة عملية جديدة وحارس منع الإرسال المزدوج.
  3. معالجة حالات عدم اليقين عند فشل الشبكة (`NFR-004`) بعرض رسالة واضحة وتوجيه المستخدم للتحقق من القائمة قبل إعادة الإرسال.
  4. تحديث اختبارات الشاشة.
- **الاعتماديات:** `P3-07`.
- **معايير القبول:**
  - [x] خلو `lib/ui/screens/payments/` من `_samplePayments` وأي مفاتيح تجريبية.
  - [x] تنفيذ التسجيل والتخصيص والاسترداد عبر `PaymentsController` بدقة `DecimalMoney` و`CurrencyPlaces`.
  - [x] اجتياز اختبارات الشاشة والمراجعة المستقلة (`G6` — عمليات مالية حساسة).
- **ملاحظة التوازي:** متوازية ضمن `G-P3-B` مع `P3-09`.

---

### `P3-09` — تكامل المرتجعات (`Sales Returns`)

- **المشكلة التي تحلها:** اعتماد [`sales_returns_screen.dart`](../../../lib/ui/screens/returns/sales_returns_screen.dart) على `SalesReturnRecord.sample` وعدم ربط دورة المرتجع بالخادم.
- **الهدف الذي تحققه:** ربط إنشاء المرتجع واعتماده ومعالجة أثره المالي/المخزني بـ `ReturnsController` و`ReturnsRepository`.
- **نطاق المهمة:** يشمل `lib/ui/screens/returns/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة `SalesReturnRecord.sample` وربط الشاشة بـ `ReturnsController`.
  2. ربط اختيار الفاتورة/التسليم الأصلي والتحقق من الكميات القابلة للإرجاع بالخادم.
  3. معالجة حوارات التأكيد غير القابلة للتراجع وأخطاء `409`/`422`.
  4. تحديث اختبارات الشاشة.
- **الاعتماديات:** `P3-06`، `P3-07`.
- **معايير القبول:**
  - [x] إزالة `SalesReturnRecord.sample` من `lib/ui/screens/returns/`.
  - [x] نجاح عمليات القائمة والتفاصيل والإنشاء والاعتماد عبر `ReturnsController`، ونجاح الاختبارات.
- **ملاحظة التوازي:** متوازية ضمن `G-P3-B` مع `P3-08`.

---

### `P3-10` — تكامل التقارير التشغيلية (`Operational Reports`)

- **المشكلة التي تحلها:** اعتماد شاشات التقارير في `lib/ui/screens/reports/` على بيانات تجريبية وعدم جلب تقارير المبيعات والتحصيل والذمم المدينة من الخادم.
- **الهدف الذي تحققه:** ربط شاشات التقارير بـ `ReportsController` و`ReportsRepository` مع دعم المرشحات الزمنية والعملات والتصدير/العرض الآمن.
- **نطاق المهمة:** يشمل `lib/ui/screens/reports/` واختباراتها.
- **خطوات التنفيذ:**
  1. إزالة البيانات التجريبية من `lib/ui/screens/reports/` وربطها بـ `ReportsController`.
  2. ربط مرشحات التاريخ والفرع والعملة والعميل بطلبات `ReportsRepository`.
  3. التحقق من عرض الأرقام الجدولية (Tabular Figures) وعزل LTR للأرقام في RTL.
  4. تحديث اختبارات الشاشة.
- **الاعتماديات:** `P3-05`، `P3-07`، `P3-08`.
- **معايير القبول:**
  - [x] خلو `lib/ui/screens/reports/` من البيانات التجريبية.
  - [x] جلب وعرض التقارير التشغيلية عبر `ReportsController` بدقة `DecimalMoney` و`CurrencyPlaces`، ونجاح الاختبارات.
