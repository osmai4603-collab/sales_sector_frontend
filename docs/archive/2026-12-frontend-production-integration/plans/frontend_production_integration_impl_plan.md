# الخطة التنفيذية الشاملة — تكامل واجهة قطاع المبيعات والجاهزية الإنتاجية (`frontend_production_integration`)

> [!NOTE]
> **حالة الوثيقة:** مؤرشفة (`Archived`) | **تاريخ الاعتماد والأرشفة:** 2026-12-17
> **السبب:** اكتمال وتنفيذ واعتماد جميع مراحل الخطة P1..P4 واعتماد P4-06.
> **المرجع النشط البديل:** لا يوجد — سجل تاريخي نهائي.

- **نوع الخطة:** `frontend_production_integration`
- **الغرض:** تحويل مشروع `sales_sector_frontend` من نموذج واجهات تفاعلي يعتمد على بيانات محلية ثابتة إلى تطبيق تشغيلي متكامل بالكامل مع `sales_backend`، مع معالجة فجوات الأمن، إدارة الحالة، الدقة المالية، معالجة الأخطاء، سياسة إعادة المحاولة، الجاهزية الإنتاجية، وبوابات التحقق والـ CI.
- **المرجع:**
  - تقرير التقييم الهندسي المرفق (المستند إلى لقطة `2026-12-11` / `ea2a24e`).
  - التحقق الميداني من حالة المستودع الحالية (`HEAD: 37e0f86` بتاريخ `2026-12-14`).
  - وثائق المشروع في [`docs/README.md`](../../README.md) و[`docs/plans/repositories_and_di_plan.md`](../repositories_and_di_plan.md).
  - حزمة مهارتي التخطيط وسلامة التنفيذ [`execution_plan_safety`](../../../.agent/skills/execution_plan_safety/README.md) (`execute-plan-lifecycle` v2.0.0 و`execution-safety` v2.0.0).
- **تاريخ الإنشاء:** 2026-12-16
- **آخر تحديث:** 2026-12-16

---

## 0. خلاصة التحقق من التقييم السابق (Baseline Verification)

تم فحص جميع نقاط التقييم السابق مقابل الكود الفعلي في المستودع (`37e0f86`)، والنتيجة أن **التحليل صحيح وسليم جوهريًا**، مع تحديث زمني مهم واحد:

1. **ما تم إنجازه بالفعل بعد لقطة `2026-12-11`:**
   - في `2026-12-14` (`commit 37e0f86: 1.07 repository building`) تم إنشاء طبقة المستودعات تحت [`lib/repositories/`](../../../lib/repositories/repositories.dart) (12 مستودعًا تغطي وحدات `SalesClient` كافة) وتسجيلها في [`injection.dart`](../../../lib/core/di/injection.dart) مع اختبارات [`test/repositories/`](../../../test/repositories/repositories_di_test.dart).
2. **ما يزال قائمًا ومؤكدًا في الكود الحالي:**
   - شاشات `lib/ui/screens/*` لا تستدعي أي مستودع ولا `SalesClient`، وما تزال تعتمد على بيانات محلية ثابتة (`_sampleCustomers`، `_sampleQuotations()`، `SalesOrderData.sample()`، `DeliveryOrderData.sample()`، `SalesInvoice.samples()`، `_samplePayments`، `SalesReturnRecord.sample`).
   - المجلدات [`lib/logic/`](../../../lib/logic/) و[`lib/data/`](../../../lib/data/) فارغة ولا توجد طبقة تطبيق/إدارة حالة (State Management) تربط الشاشات بالمستودعات.
   - `SessionScope` في [`session_scope_guard.dart`](../../../lib/ui/layouts/session_scope_guard.dart) و[`app_shell.dart`](../../../lib/ui/layouts/app_shell.dart) ما يزال بقيم ثابتة (`tenant-01`, `comp-ye-01`, `user-01`)، وزر الاستعادة يطلق `SessionEvent.restored` دون مصادقة فعلية.
   - `TokenStorageProvider` في [`token_storage_provider.dart`](../../../lib/core/network/token_storage_provider.dart) ما يزال يعتمد على `SharedPreferences`.
   - [`GlobalErrorController`](../../../lib/ui/widgets/global_error_controller.dart) غير مربوط بتدفق الشبكة، و`mapDioError()` في [`network.dart`](../../../lib/core/network/network.dart) لا يستخرج `code` و`message` و`correlation_id` ولا يميز `409` و`422`.
   - الحسابات والنماذج في الشاشات ما تزال تستخدم `double`، و`SalesMonetaryField` و`PricingLineGrid` تفرض `decimalPlaces = 2` (و`quotations_screen.dart` يفرض `3`) بدل الاشتقاق من `CurrencyPlaces`.
   - [`RetryInterceptor`](../../../lib/core/network/interceptors/retry_interceptor.dart) يعيد محاولة `POST`/`PATCH` عند أخطاء الشبكة و5xx دون قصرها على القراءة الآمنة أو التحقق من `Idempotency`.
   - `API_BASE_URL` في `injection.dart` ما يزال يعتمد `http://127.0.0.1:8080` كقيمة افتراضية صامتة.
   - لا توجد إعدادات CI (`.github/` أو `.gitlab-ci.yml`)، وما يزال هناك انحراف بين [`docs/README.md`](../../README.md) (`31e4abd`) و[`docs/ui-requirements/README.md`](../../ui-requirements/README.md) (`8b59712`).

---

## 1. المراحل

| المرحلة | الهدف | المهام | الاعتماديات | ملف التفاصيل |
| --- | --- | --- | --- | --- |
| `P1` | تثبيت أساس التطبيق: مطابقة الوثائق، إعدادات البيئات، أمن الهوية والجلسة، عقد الأخطاء، سياسة Retry/Idempotency، والدقة المالية | `P1-01` .. `P1-07` | لا شيء | [P1_foundation_security_network.md](P1_foundation_security_network.md) |
| `P2` | تصميم واعتماد معمارية التطبيق (Frontend Application Architecture) وبناء طبقة الحالة والمحوّلات وتنظيف الهياكل المهجورة | `P2-01` .. `P2-05` | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | [P2_application_state_architecture.md](P2_application_state_architecture.md) |
| `P3` | ربط وحدات الأعمال العشر (دورة O2C كاملة) بالمستودعات وطبقة الحالة وإزالة البيانات التجريبية من الشاشات | `P3-01` .. `P3-10` | `P2` (اكتمال جميع مهامها واعتماد المرحلة) | [P3_business_cycle_integration.md](P3_business_cycle_integration.md) |
| `P4` | التحقق الإنتاجي الشامل: اختبارات التكامل وO2C وSoD والفشل ودقة العملات والـ Accessibility وبوابة CI/CD وتجهيز Release | `P4-01` .. `P4-06` | `P3` (اكتمال جميع مهامها واعتماد المرحلة) | [P4_verification_ci_production_readiness.md](P4_verification_ci_production_readiness.md) |

---

## 2. حالة المهام

| المهمة | المرحلة | الحالة | الاعتماديات | سبب الحجب/الإجراء المطلوب | ملف ARD |
| --- | --- | --- | --- | --- | --- |
| `P1-01` | `P1` | معتمدة | لا شيء | — | [ARD-P1-01.md](../../../archive/ard/ARD-P1-01.md) |
| `P1-02` | `P1` | معتمدة | لا شيء | مكتملة ومتحققة | [ARD-P1-02](../../ard/ARD-P1-02.md) |
| `P1-03` | `P1` | معتمدة | `P1-02` | مكتملة ومتحققة | [ARD-P1-03](../../ard/ARD-P1-03.md) |
| `P1-04` | `P1` | معتمدة | `P1-03` | مكتملة ومتحققة؛ اعتماد الجلسة الديناميكية وحراس المسارات | [ARD-P1-04](../../../archive/ard/ARD-P1-04.md) |
| `P1-05` | `P1` | معتمدة | `P1-01` | مكتملة ومتحققة | [ARD-P1-05](../../ard/ARD-P1-05.md) |
| `P1-06` | `P1` | معتمدة | `P1-01` | مكتملة ومتحققة؛ Retry محدود والكتابة مشروطة بـ Idempotency | [ARD-P1-06](../../../archive/ard/ARD-P1-06.md) |
| `P1-07` | `P1` | معتمدة | `P1-01` | مكتملة ومتحققة؛ الدقة العشرية وCurrencyPlaces معتمدان | [ARD-P1-07](../../../archive/ard/ARD-P1-07.md) |
| `P2-01` | `P2` | معتمدة | `P1` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة؛ الاعتماد الوثائقي `[ARD-P2-01](../../ard/ARD-P2-01.md)` | [ARD-P2-01](../../ard/ARD-P2-01.md) |
| `P2-02` | `P2` | معتمدة | `P2-01` | مكتملة ومتحققة؛ نواة الحالات والأوامر وحارس الإرسال المزدوج وتوجيه الأخطاء معتمدة | [ARD-P2-02](../../ard/ARD-P2-02.md) |
| `P2-03` | `P2` | معتمدة | `P2-01`، `P1-07` | مكتملة ومتحققة؛ محوّلات العشر وحدات ونماذج عرض عُشرية الدقة | [ARD-P2-03](../../ard/ARD-P2-03.md) |
| `P2-04` | `P2` | معتمدة | `P2-02`، `P2-03` | مكتملة ومتحققة؛ Controllers العشر مسجلة في GetIt واختبارات الوحدات مكتملة | [ARD-P2-04](../../ard/ARD-P2-04.md) |
| `P2-05` | `P2` | معتمدة | `P2-01` | مكتملة ومتحققة؛ إزالة مجلدات `lib/logic/` و`lib/data/` الفارغة | [ARD-P2-05](../../ard/ARD-P2-05.md) |
| `P3-01` | `P3` | معتمدة | `P2` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة؛ تكامل العملاء عبر Controller/Repository وحالات التحميل والفراغ والأخطاء واختبارات Fake؛ قيد UpdateCustomer غير المكشوف موثق | [ARD-P3-01](../../ard/ARD-P3-01.md) |
| `P3-02` | `P3` | معتمدة | `P2` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة؛ تكامل CatalogController/CatalogRepository والشاشة والاختبارات معتمد | [ARD-P3-02](../../ard/ARD-P3-02.md) |
| `P3-03` | `P3` | معتمدة | `P3-01`، `P3-02` | مكتملة ومتحققة؛ تكامل PricingController/PricingRepository وCurrencyPlaces والاختبارات المعتمدة | [ARD-P3-03](../../ard/ARD-P3-03.md) |
| `P3-04` | `P3` | معتمدة | `P3-03` | مكتملة ومتحققة؛ تكامل QuotationsController/QuotationsRepository، دورة الإنشاء والتأكيد والتحويل عبر Fake، ودقة CurrencyPlaces معتمدة | [ARD-P3-04](../../ard/ARD-P3-04.md) |
| `P3-05` | `P3` | معتمدة | `P3-04` | مكتملة ومتحققة؛ تكامل أوامر البيع والاعتمادات وفصل الواجبات عبر `OrdersController` والمستودع ومفاتيح Idempotency والاختبارات المعتمدة | [ARD-P3-05](../../ard/ARD-P3-05.md) |
| `P3-06` | `P3` | معتمدة | `P3-05` | مكتملة ومتحققة؛ تكامل التسليم الجزئي والكلي عبر `FulfillmentController` و`OrdersController` ومفتاح `Idempotency-Key` وبيانات `DecimalMoney` واختبارات الشاشة المعتمدة | [ARD-P3-06](../../ard/ARD-P3-06.md) |
| `P3-07` | `P3` | معتمدة | `P3-05`، `P3-06` | مكتملة ومتحققة؛ تكامل قائمة الفواتير والتفاصيل والإصدار والترحيل والإشعارات عبر `InvoicingController` و`InvoicingRepository` بدقة `DecimalMoney` و`CurrencyPlaces` وفصل الواجبات والاختبارات المعتمدة | [ARD-P3-07](../../ard/ARD-P3-07.md) |
| `P3-08` | `P3` | معتمدة | `P3-07` | مكتملة ومتحققة؛ تكامل المدفوعات والاستردادات والاعتمادات وفصل الواجبات والتخصيص ومفاتيح `Idempotency-Key` والاختبارات المعتمدة | [ARD-P3-08](../../ard/ARD-P3-08.md) |
| `P3-09` | `P3` | معتمدة | `P3-06`، `P3-07` | مكتملة ومتحققة؛ تكامل المرتجعات والقائمة والتفاصيل والإنشاء والاعتماد والفحص والإكمال عبر `ReturnsController` و`ReturnsRepository` ومفاتيح `Idempotency-Key` وحوارات التأكيد والاختبارات المعتمدة | [ARD-P3-09](../../ard/ARD-P3-09.md) |
| `P3-10` | `P3` | معتمدة | `P3-05`، `P3-07`، `P3-08` | مكتملة ومتحققة؛ تكامل التقارير عبر `ReportsController` و`ReportsRepository`، فلاتر الفترة والأعمار المرقمة وحالات التحميل والخطأ والفراغ وأرقام `DecimalMoney` المعتمدة | [ARD-P3-10](../../ard/ARD-P3-10.md) |
| `P4-01` | `P4` | معتمدة | `P3` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة؛ اختبارات عقود `sales_api`، تكامل المستودعات الـ12، وتجارب `AuthInterceptor` و`RetryInterceptor` و`mapDioError` و`GlobalErrorController` نجحت | [ARD-P4-01](../../ard/ARD-P4-01.md) |
| `P4-02` | `P4` | معتمدة | `P4-01` | مكتملة ومتحققة؛ دورة O2C الكاملة واختبارات RBAC/SoD نجحت عبر Backend وهمي مشترك وControllers حقيقية ومسارات التطبيق | [ARD-P4-02](../../ard/ARD-P4-02.md) |
| `P4-03` | `P4` | معتمدة | `P4-01` | مكتملة ومتحققة؛ اختبارات `Timeout/connectionError/503` والنقر المزدوج ودقة JPY/YER/USD/KWD/OMR نجحت | [ARD-P4-03](../../ard/ARD-P4-03.md) |
| `P4-04` | `P4` | معتمدة | `P3` (اكتمال جميع مهامها واعتماد المرحلة) | مكتملة ومتحققة؛ اختبارات RTL/LTR والثيمات والإتاحة نجحت دون مخالفات حرجة موثقة | [ARD-P4-04](../../../archive/ard/ARD-P4-04.md) |
| `P4-05` | `P4` | معتمدة | `P4-01`، `P4-02`، `P4-03`، `P4-04` | مكتملة ومتحققة؛ بوابة CI تنفذ التحليل واختبارات الحزمة والتطبيق وبناء Web Release بنجاح | [ARD-P4-05](../../ard/ARD-P4-05.md) |
| `P4-06` | `P4` | معتمدة | `P4-05` | مكتملة ومتحققة؛ مراجعة كاملة لجميع تقارير ARD الـ28 وبناء تقرير الجاهزية وأرقام التشغيل واعتماد P1..P4 | [ARD-P4-06](../../ard/ARD-P4-06.md) |

---

## 3. تفاصيل المهام (موزعة على ملفات المراحل)

لضمان وضوح القراءة وسهولة الصيانة دون إطالة مفرطة في ملف واحد، جرى تفصيل المهام الـ 28 (مع الحقول الإلزامية الستة كاملة وملاحظات التوازي وتقييم المخاطر وبوابات `execution-safety`) في الملفات التالية داخل هذا المجلد:

- **المرحلة `P1` — تثبيت الأساس والأمن والشبكة والدقة المالية:** [`P1_foundation_security_network.md`](P1_foundation_security_network.md)
- **المرحلة `P2` — معمارية التطبيق وطبقة الحالة:** [`P2_application_state_architecture.md`](P2_application_state_architecture.md)
- **المرحلة `P3` — التكامل التجاري للشاشات (دورة O2C):** [`P3_business_cycle_integration.md`](P3_business_cycle_integration.md)
- **المرحلة `P4` — التحقق الإنتاجي وCI/CD والاعتماد النهائي:** [`P4_verification_ci_production_readiness.md`](P4_verification_ci_production_readiness.md)

---

## 4. الاعتماديات والتوازي

### 4.1 خريطة الاعتماديات

| المهمة | تعتمد على |
| --- | --- |
| `P1-01` | لا شيء |
| `P1-02` | لا شيء |
| `P1-03` | `P1-02` |
| `P1-04` | `P1-03` |
| `P1-05` | `P1-01` |
| `P1-06` | `P1-01` |
| `P1-07` | `P1-01` |
| `P2-01` | `P1` (اكتمال جميع مهامها واعتماد المرحلة) |
| `P2-02` | `P2-01` |
| `P2-03` | `P2-01`، `P1-07` |
| `P2-04` | `P2-02`، `P2-03` |
| `P2-05` | `P2-01` |
| `P3-01` | `P2` (اكتمال جميع مهامها واعتماد المرحلة) |
| `P3-02` | `P2` (اكتمال جميع مهامها واعتماد المرحلة) |
| `P3-03` | `P3-01`، `P3-02` |
| `P3-04` | `P3-03` |
| `P3-05` | `P3-04` |
| `P3-06` | `P3-05` |
| `P3-07` | `P3-05`، `P3-06` |
| `P3-08` | `P3-07` |
| `P3-09` | `P3-06`، `P3-07` |
| `P3-10` | `P3-05`، `P3-07`، `P3-08` |
| `P4-01` | `P3` (اكتمال جميع مهامها واعتماد المرحلة) |
| `P4-02` | `P4-01` |
| `P4-03` | `P4-01` |
| `P4-04` | `P3` (اكتمال جميع مهامها واعتماد المرحلة) |
| `P4-05` | `P4-01`، `P4-02`، `P4-03`، `P4-04` |
| `P4-06` | `P4-05` |

### 4.2 مجموعات التنفيذ المتوازي المرشحة

| المجموعة | المهام | اعتمادياتها | التداخل والقيود | حالة السماح بالتوازي |
| --- | --- | --- | --- | --- |
| `G-P1-A` | `P1-01`، `P1-02` | لا توجد علاقة اعتماد بينهما | `P1-01` تعدل `docs/` فقط؛ `P1-02` تعدل `lib/core/config/` و`injection.dart` | `SAFE` (بشرط حصر `P1-01` في `docs/`) |
| `G-P1-B` | `P1-05`، `P1-06`، `P1-07` | جميعها تعتمد على `P1-01` فقط | `P1-05` و`P1-06` تشتركان في `lib/core/network/` و`injection.dart`؛ `P1-07` تعدل `lib/core/utils/` و`lib/core/widgets/sales_monetary_field.dart` | `CONDITIONAL`: `P1-07` متوازية مع (`P1-05` ثم `P1-06` تتابعيًا) |
| `G-P2-A` | `P2-02`، `P2-03`، `P2-05` | تعتمد على `P2-01` (و`P1-07` لـ `P2-03`) | `P2-02` في `lib/application/core/`، `P2-03` في `lib/application/mappers/`، `P2-05` تحذف/تنظف `lib/logic/` و`lib/data/` | `SAFE` |
| `G-P3-A` | `P3-01`، `P3-02` | تعتمدان على `P2` | شاشات منفصلة (`customers/` و`catalog/`)؛ تشتركان في `AppRouter` عند الحاجة فقط | `SAFE` مع حجز `app_router.dart` لمنسق الدمج |
| `G-P3-B` | `P3-08`، `P3-09` | تعتمدان على `P3-06`/`P3-07` | `payments/` مقابل `returns/`؛ كلاهما يقرأ من `Invoicing` دون تعديل ملفاتها | `SAFE` |
| `G-P4-A` | `P4-01`، `P4-04` | تعتمدان على `P3` | `P4-01` في `test/integration/` و`packages/sales_api/test/`؛ `P4-04` في `test/ui/a11y_rtl_test.dart` | `SAFE` |
| `G-P4-B` | `P4-02`، `P4-03` | تعتمدان على `P4-01` | ملفات اختبار منفصلة في `test/e2e/` و`test/resilience/` | `SAFE` |

### 4.3 ملكية الملفات والتنسيق والدمج

| المهمة | الملفات/الحزم التي تملك حق تعديلها | الملفات المشتركة المحظور تعديلها دون تنسيق | مسؤول التنسيق/الدمج |
| --- | --- | --- | --- |
| `P1-01` | `docs/README.md`, `docs/ui-requirements/**` | `packages/sales_api/**`, `lib/**` | منسق التوثيق / مالك الخطة |
| `P1-02` | `lib/core/config/**`, `lib/core/di/injection.dart` (قسم البيئة) | `lib/core/network/**` | منسق البنية الأساسية |
| `P1-03` | `lib/core/network/token_storage_provider.dart`, `lib/core/auth/**`, `pubspec.yaml` (اعتماد التخزين الآمن) | `lib/core/di/injection.dart` (يتطلب تنسيقًا)، `lib/ui/layouts/**` | منسق الأمن والمصادقة |
| `P1-04` | `lib/ui/layouts/session_scope_guard.dart`, `lib/ui/layouts/app_shell.dart`, `lib/ui/routes/app_router.dart` | `lib/core/auth/**` (قراءة فقط) | منسق الأمن والمصادقة |
| `P1-05` | `lib/core/network/network.dart`, `lib/ui/widgets/global_error_controller.dart`, `lib/core/widgets/sales_notice_banner.dart` | `lib/core/di/injection.dart`, `lib/app/sales_app.dart` | منسق الشبكة والأخطاء |
| `P1-06` | `lib/core/network/interceptors/retry_interceptor.dart`, `test/core/network/**` | `lib/core/network/network.dart` | منسق الشبكة والأخطاء |
| `P1-07` | `lib/core/utils/decimal_money.dart`, `lib/core/utils/currency_places.dart`, `lib/core/widgets/sales_monetary_field.dart` | `lib/ui/screens/**` (تُحدث في `P3`) | منسق الدقة المالية |
| `P2-01` | `docs/architecture/frontend_application_architecture.md` | أي ملفات كود تحت `lib/` | المعماري المعتمد |
| `P2-02`..`P2-04` | `lib/application/**`, `lib/core/di/injection.dart` (قسم Controllers) | `lib/repositories/**` (قراءة/استدعاء فقط ما لم يُعتمد `CHG`) | منسق طبقة التطبيق |
| `P2-05` | `lib/logic/**`, `lib/data/**` (تنظيف الهياكل الفارغة) | `lib/repositories/**`, `lib/application/**` | منسق طبقة التطبيق |
| `P3-01`..`P3-10` | مجلد الشاشة الخاص بكل مهمة تحت `lib/ui/screens/<module>/` + Controller الخاص بها | `lib/ui/routes/app_router.dart`, `lib/core/widgets/**`, `lib/repositories/**` | منسق تكامل الشاشات |
| `P4-01`..`P4-06` | `test/**`, `packages/sales_api/test/**`, `.github/workflows/**`, `docs/reports/**` | `lib/**` (إلا لإصلاح عيب موثق في `CHG` أو إعادة فتح مهمة) | قائد الجودة والإطلاق |

---

## 5. اعتماد المراحل وإدارة التغييرات

### 5.1 معايير اعتماد المرحلة

| المرحلة | معايير الاعتماد الإلزامية | الدليل المطلوب |
| --- | --- | --- |
| `P1` | 1. مطابقة وثائق `docs/ui-requirements` مع عقد `31e4abd`.<br>2. غياب أي قيمة افتراضية محلية لـ `API_BASE_URL` في بناء الإنتاج.<br>3. تخزين JWT آمن وتدفق OIDC/Refresh/Re-auth حقيقي و`SessionScope` ديناميكي.<br>4. استخراج `code` و`message` و`correlation_id` وربط `GlobalErrorController`.<br>5. قصر Retry التلقائي على القراءة الآمنة واختبار Idempotency.<br>6. وجود محرك حساب عشري دقيق و`CurrencyPlaces` ديناميكي.<br>7. نجاح `flutter analyze` وجميع الاختبارات الحالية والجديدة، ومراجعة مستقلة للمهام الأمنية والمالية (`P1-03`, `P1-04`, `P1-06`, `P1-07`). | تقارير `ARD-P1-01`..`ARD-P1-07` + مخرجات `flutter analyze` و`flutter test` + تقرير المراجعة المستقلة |
| `P2` | 1. اعتماد وثيقة `Frontend Application Architecture`.<br>2. اكتمال طبقة `lib/application/` (حالات التحميل/الخطأ/الفراغ/النجاح والمحوّلات والـ Controllers) وحقنها في `GetIt`.<br>3. إزالة `lib/logic/` و`lib/data/` الفارغة دون كسر أي استيراد.<br>4. تغطية اختبارات وحدة لجميع الـ Controllers والمحوّلات، ونجاح `flutter analyze` و`flutter test`. | تقارير `ARD-P2-01`..`ARD-P2-05` + مخرجات اختبارات `test/application/` |
| `P3` | 1. ربط جميع الشاشات العشر بـ `SalesClient`/`Repositories` عبر طبقة التطبيق.<br>2. عدم بقاء أي بيانات تجريبية ثابتة (`sample` / `_sample*`) في مسارات الإنتاج لشاشات الأعمال.<br>3. التزام كل الشاشات المالية بالدقة العشرية و`CurrencyPlaces` وقيود الصلاحيات/SoD وعزل الأرقام RTL/LTR.<br>4. نجاح اختبارات الوحدات والشاشات و`flutter analyze` دون أخطاء أو تحذيرات. | تقارير `ARD-P3-01`..`ARD-P3-10` + فحص `grep` لغياب البيانات التجريبية + نتائج الاختبارات |
| `P4` | 1. نجاح اختبارات التكامل مع `sales_api` واختبارات دورة O2C كاملة وSoD.<br>2. نجاح اختبارات الفشل وانقطاع الشبكة والتكرار ودقة العملات.<br>3. التحقق من RTL/LTR ومعايير الإتاحة (Accessibility).<br>4. تفعيل بوابة CI/CD ونجاح بناء نسخة Release بإعدادات البيئة الصحيحة.<br>5. مراجعة جاهزية الإنتاج النهائية وتوقيعها. | تقارير `ARD-P4-01`..`ARD-P4-06` + سجل تشغيل CI + تقرير جاهزية الإنتاج |

### 5.2 سجل اعتماد المراحل

| المرحلة | الحالة | تاريخ التحقق | الأدلة والنتائج | النواقص/المخاطر |
| --- | --- | --- | --- | --- |
| `P1` | معتمدة | 2026-12-17 | سجلات `ARD-P1-01`..`ARD-P1-07` واختبارات المهام المركزة والمراجعات المستقلة | لا توجد مهام P1 معلقة؛ بوابة التكامل اللاحقة تبقى ضمن P4 |
| `P2` | معتمدة | 2026-12-17 | سجلات `ARD-P2-01`..`ARD-P2-05` واختبارات طبقة التطبيق والمحوّلات والـ Controllers | لا توجد مهام P2 معلقة |
| `P3` | معتمدة | 2026-12-17 | سجلات `ARD-P3-01`..`ARD-P3-10` واختبارات تكامل الأعمال والحجب المبني على الصلاحيات | لا توجد مهام P3 معلقة |
| `P4` | معتمدة | 2026-12-17 | سجل `ARD-P4-01`..`ARD-P4-06`، بوابة CI، 14 اختبارًا لحزمة `sales_api`، 165 اختبارًا للتطبيق، وبناء Web Release | جاهزة للإطلاق الإنتاجي؛ الاعتماد التشغيلي النهائي من مالك القرار يبقى عملية تنظيمية خارج المستودع |

### 5.3 سجل تغييرات الخطة

| المعرّف | التاريخ | التغيير وسببه | الأثر على النطاق/الاعتماديات/التوازي/المخاطر | الموافقة | الحالة |
| --- | --- | --- | --- | --- | --- |
| `CHG-001` | 2026-12-16 | اعتماد خط الأساس المحدّث بعد commit `37e0f86` (وجود `lib/repositories/` مسبقًا) وإسقاط إعادة بناء المستودعات من الخطة | إزالة مهمة بناء المستودعات المكررة والانتقال مباشرة من تثبيت الأساس (`P1`) إلى طبقة التطبيق (`P2`) | غير مطلوبة (توصيف واقع مستودع قائم) | مطبق |
