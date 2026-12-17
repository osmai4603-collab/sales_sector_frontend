# المرحلة `P1` — تثبيت أساس التطبيق والأمن والشبكة والدقة المالية

> [!NOTE]
> **حالة الوثيقة:** مؤرشفة (`Archived`) | **تاريخ الأرشفة:** 2026-12-17
> **السبب:** أصبحت تفاصيل مرحلة P1 جزءًا من الخطة المعتمدة والمغلقة.

- **الخطة الأم:** [frontend_production_integration_impl_plan.md](frontend_production_integration_impl_plan.md)
- **المهام:** `P1-01` .. `P1-07`
- **ملاحظة سلامة التنفيذ (`execution-safety`):** المهام `P1-03`، `P1-04`، `P1-06`، `P1-07` تمس المصادقة والصلاحيات وإعادة المحاولة والمنطق المالي؛ لذا تُصنّف **عالية/حرجة المخاطر** وتتطلب اجتياز بوابات `G0`–`G3` قبل التعديل، ومراجعة مستقلة (`G6`) قبل الإغلاق، مع سجل نقطة استعادة `docs/execution/EXEC-<task-id>.md` عند طول التنفيذ.

---

## `P1-01` — مواءمة الوثائق والعقود مع إصدار Backend المعتمد (`31e4abd`)

- **المشكلة التي تحلها:** وجود انحراف بين [`docs/README.md`](../../README.md) الذي يشير إلى `sales_backend` commit `31e4abd` (`2026-12-11`) وبين [`docs/ui-requirements/README.md`](../../ui-requirements/README.md) و[`06-nfr-priorities-and-gaps.md`](../../ui-requirements/06-nfr-priorities-and-gaps.md) اللذين يشيران إلى `8b59712` (`2026-12-09`) وتصنيف مسارات `GET` متوفرة فعليًا على أنها `GAP-001` مفتوحة.
- **الهدف الذي تحققه:** توحيد المرجعية التوثيقية لعقود OpenAPI و`ui-requirements` على لقطة `31e4abd` وإغلاق الفجوات المسجلة خطأً حتى لا يبني الفريق تكامله على قيود منتهية أو يتجاهل قيودًا جديدة.
- **نطاق المهمة:** يشمل مراجعة وتحديث ملفات `docs/ui-requirements/` ومقارنتها مع [`docs/contracts/openapi/v1/openapi.yaml`](../../contracts/openapi/v1/openapi.yaml) و[`docs/contracts/openapi/v1/errors-contract.md`](../../contracts/openapi/v1/errors-contract.md)؛ ولا يشمل تعديل كود Dart في `lib/` أو `packages/sales_api/`.
- **خطوات التنفيذ:**
  1. حصر جميع مسارات `GET` والـ Endpoints الموجودة في `openapi.yaml` (عملاء، كتالوج، عروض أسعار، أوامر، فواتير، مدفوعات، مرتجعات، تقارير).
  2. تحديث جدول الفجوات في `06-nfr-priorities-and-gaps.md` وملف `docs/ui-requirements/README.md` لإسقاط ما أُغلق في `31e4abd` وتوثيق الفجوات الفعلية المتبقية فقط.
  3. توثيق أي فروق بين `openapi.yaml` و`packages/sales_api` إن وجدت، وتسجيلها في ملخص المطابقة.
- **الاعتماديات:** لا شيء.
- **معايير القبول:**
  - [x] إشارة `docs/ui-requirements/README.md` إلى `31e4abd` متطابقة مع `docs/README.md`.
  - [x] تحديث حالة `GAP-001` والفجوات المرتبطة بمسارات `GET` استنادًا إلى أدلة من `openapi.yaml`.
  - [x] وجود جدول مطابقة موثق بين وحدات `openapi.yaml` و`SalesClient` دون أي تعارض غير مسجل.
- **اعتماد التنفيذ:** معتمدة بتاريخ `2026-12-17` بعد التحقق من نطاق التعديل ومطابقة OpenAPI و`SalesClient`. سجل الأدلة: [`ARD-P1-01.md`](../../../archive/ard/ARD-P1-01.md).
- **ملاحظة التوازي:** متوازية ضمن المجموعة `G-P1-A` مع `P1-02`؛ تلتزم `P1-01` بتعديل `docs/` فقط ولا تمس `lib/`.

---

### `P1-02` — فصل إعدادات البيئات ومنع القيمة المحلية الافتراضية في الإنتاج

- **المشكلة التي تحلها:** تعريف `API_BASE_URL` في [`lib/core/di/injection.dart`](../../../lib/core/di/injection.dart) بقيمة افتراضية `'http://127.0.0.1:8080'`، مما يشكل خطرًا تشغيليًا جسيمًا إذا صدر بناء إنتاجي دون تمرير الإعداد المطلوب.
- **الهدف الذي تحققه:** فرض إعدادات بيئة صريحة (`dev`, `staging`, `prod`) بحيث يفشل البناء الإنتاجي فورًا عند غياب `API_BASE_URL` أو إعدادات OIDC المطلوبة.
- **نطاق المهمة:** يشمل إنشاء طبقة إعدادات البيئة `lib/core/config/app_config.dart` وتحديث `injection.dart` ونقطة الإقلاع؛ ولا يشمل تنفيذ منطق OIDC نفسه (`P1-03`).
- **خطوات التنفيذ:**
  1. إنشاء `AppEnvironment` و`AppConfig` يقرآن `--dart-define` (`APP_ENV`, `API_BASE_URL`, `OIDC_ISSUER`, `OIDC_CLIENT_ID`, `OIDC_REDIRECT_URI`).
  2. السماح بالقيمة الافتراضية المحلية فقط عندما يكون `APP_ENV=dev` (أو في اختبارات الوحدة المصرّح بها)، ورمي `StateError` واضح عند الإقلاع إذا غاب `API_BASE_URL` أو كان يبدأ بـ `http://127.0.0.1` أو `localhost` في `staging`/`prod`.
  3. تحديث `injection.dart` لاستخدام `AppConfig` بدل `String.fromEnvironment` المباشر.
  4. إضافة اختبارات وحدة للتحقق من فشل التهيئة عند نقص إعدادات `prod`.
- **الاعتماديات:** لا شيء.
- **معايير القبول:**
  - [ ] وجود `AppConfig` مع تحقق إلزامي من `API_BASE_URL` وبيئة التشغيل.
  - [ ] فشل التهيئة صراحةً في وضع `prod` عند غياب `API_BASE_URL` أو استخدام عنوان محلي.
  - [ ] نجاح اختبارات الوحدة الجديدة في `test/core/config/` ونجاح `flutter analyze`.
- **ملاحظة التوازي:** متوازية ضمن المجموعة `G-P1-A` مع `P1-01`؛ لا تعدّل `docs/ui-requirements/`.

---

### `P1-03` — تأمين تخزين JWT وتكامل المصادقة (OIDC / Refresh / Re-auth)

- **المشكلة التي تحلها:** تخزين رمز JWT في `SharedPreferences` عبر [`token_storage_provider.dart`](../../../lib/core/network/token_storage_provider.dart)، وغياب تدفق فعلي للحصول على الرمز وتجديده (Refresh Token) أو إعادة المصادقة عند انتهاء الجلسة.
- **الهدف الذي تحققه:** استبدال التخزين غير الآمن بتخزين مشفر مخصص لكل منصة (`flutter_secure_storage` أو بديل معتمد)، وتنفيذ دورة حياة كاملة للـ Access/Refresh Token وتكامل OIDC/Identity Provider.
- **نطاق المهمة:** يشمل `TokenStorageProvider`، خدمة المصادقة `lib/core/auth/`، وربط `AuthRepository` و`AuthInterceptor` بتجديد الرمز؛ ولا يشمل تعديل `AppShell` أو `AppRouter` (`P1-04`).
- **خطوات التنفيذ:**
  1. إضافة حزمة التخزين الآمن المعتمدة (مثل `flutter_secure_storage`) ومراجعة توافقها في `pubspec.yaml` (`execution-safety` §11.3).
  2. تحديث `TokenStorageProvider` لحفظ واسترجاع ومسح `access_token` و`refresh_token` و`id_token` وتاريخ الانتهاء من المخزن الآمن فقط (مع تنظيف أي بقايا قديمة في `SharedPreferences` عند الهجرة).
  3. تنفيذ `AuthService` للتكامل مع OIDC / `AuthRepository` (تسجيل الدخول، استبدال الرمز، تجديد `RefreshToken` بقفل تزامني `Completer` لمنع تعدد طلبات التجديد المتزامنة عند `401`).
  4. تحديث `AuthInterceptor` في `lib/core/network/` لمحاولة التجديد مرة واحدة عند `401` قبل إعلان انتهاء الجلسة `SessionEvent.expired`، وحذف الرموز فقط عند فشل التجديد.
  5. كتابة اختبارات وحدة تغطي حفظ الرموز، التجديد المتزامن، وفشل التجديد.
- **الاعتماديات:** `P1-02`.
- **معايير القبول:**
  - [x] عدم تخزين أي رمز وصول أو تحديث في `SharedPreferences`.
  - [x] وجود آلية تجديد رمز أحادية التنفيذ (Single-flight refresh) عند استلام `401`.
  - [x] عدم طباعة أو تسجيل أي JWT أو سر في السجلات أو التقارير (`execution-safety` §5.3).
  - [x] اجتياز اختبارات الوحدة والمراجعة المستقلة (`G6` — مهمة أمنية عالية المخاطر).

---

### `P1-04` — استبدال `SessionScope` الثابت بنطاق جلسة حقيقي وربط الصلاحيات وإعادة المصادقة

- **المشكلة التي تحلها:** اعتماد [`session_scope_guard.dart`](../../../lib/ui/layouts/session_scope_guard.dart) و[`app_shell.dart`](../../../lib/ui/layouts/app_shell.dart) على قيم ثابتة (`tenant-01`, `comp-ye-01`, `user-01`, أدوار ثابتة)، واكتفاء زر إعادة المصادقة بإطلاق `SessionEvent.restored` دون مصادقة فعلية.
- **الهدف الذي تحققه:** ربط `SessionScope` بهوية المستخدم الفعلية وادعاءات الجلسة (Tenant/Company/User/Roles/Permissions)، وتحويل شاشة انتهاء الجلسة إلى تدفق إعادة مصادقة حقيقي.
- **نطاق المهمة:** يشمل `SessionScope`، `SessionScopeGuard`، `AppShell`، وربط حراس المسارات في `AppRouter` بنطاق الجلسة الديناميكي؛ ولا يشمل تفاصيل الصلاحيات داخل كل شاشة أعمال (`P3`).
- **خطوات التنفيذ:**
  1. تحويل `SessionScope` إلى نموذج يُبنى ديناميكيًا من بيانات الجلسة المعتمدة القادمة من `AuthService` / `UserProfile` (مع دعم حالة `unauthenticated` دون قيم افتراضية وهمية).
  2. تحديث `SessionScopeGuard` بحيث يستدعي زر «إعادة المصادقة» تدفق تسجيل الدخول/التجديد الفعلي عبر `AuthService`، ولا يُطلق `SessionEvent.restored` إلا بعد نجاح المصادقة واستلام رمز صالح.
  3. تحديث `AppShell` لقراءة `SessionScope` الحالي من مزوّد الجلسة وعرض Tenant/Company/User الحقيقيين مع زر تسجيل خروج فعلي.
  4. تحديث `AppRouter` للتحقق من الجلسة والأدوار الفعلية في `redirect` ومنع الوصول المباشر عبر الروابط العميقة عند غياب الصلاحية.
  5. إضافة اختبارات Widget/Router تثبت منع الوصول دون صلاحية وعدم استعادة الجلسة بالضغط الشكلي.
- **الاعتماديات:** `P1-03`.
- **معايير القبول:**
  - [x] إزالة القيم الثابتة (`tenant-01`, `comp-ye-01`, `user-01`) من `SessionScope` و`AppShell`.
  - [x] زر إعادة المصادقة في `SessionScopeGuard` يمر عبر `AuthService` ولا يطلق `SessionEvent.restored` مباشرة.
  - [x] فشل الوصول في `AppRouter` للمستخدم غير المصادق أو المفتقد للدور المطلوب، واجتياز الاختبارات والمراجعة المستقلة (`G6`).
  - **اعتماد التنفيذ:** معتمدة بتاريخ `2026-12-17` بعد اجتياز التحليل واختبارات الجلسة والمسارات وإعادة المحاولة ومراجعة G6. سجل الأدلة: [`ARD-P1-04.md`](../../../archive/ard/ARD-P1-04.md)، [`EXEC-P1-04.md`](../../../execution/EXEC-P1-04.md).

---

### `P1-05` — استكمال عقد الأخطاء (`code`, `message`, `correlation_id`) وربطه بـ `GlobalErrorController`

- **المشكلة التي تحلها:** عدم استخراج `mapDioError()` في [`network.dart`](../../../lib/core/network/network.dart) لحقول `code` و`message` و`correlation_id` من استجابة الخادم، وعدم التمييز بين `409` (تضارب الحالة) و`422` (قواعد المجال/الائتمان/SoD)، وعدم ربط [`GlobalErrorController`](../../../lib/ui/widgets/global_error_controller.dart) بتدفق الشبكة.
- **الهدف الذي تحققه:** نقل كل خطأ API بشكل منظم ودقيق من طبقة الشبكة إلى طبقة التطبيق و`SalesNoticeBanner` مع حفظ `correlation_id` للتحقيق والدعم.
- **نطاق المهمة:** يشمل تحديث `ApiError` (أو نماذج الأخطاء في `sales_api`/التطبيق)، `mapDioError()`، ربط `GlobalErrorController`، وعرض `correlation_id` في `SalesNoticeBanner` عند الأخطاء الخادمية/المجالية.
- **خطوات التنفيذ:**
  1. مراجعة [`docs/contracts/openapi/v1/errors-contract.md`](../../contracts/openapi/v1/errors-contract.md) لتثبيت حقول الاستجابة القياسية (`code`, `message`, `details`, `correlation_id` أو ترويسة `X-Correlation-ID`).
  2. تحديث `mapDioError()` لاستخراج `code`, `message`, `correlation_id` وتصنيف `403` (تمييز الصلاحيات vs SoD عبر `code`), `409` (`ConflictError`), و`422` (`DomainRuleError` / `ValidationError`).
  3. توفير آلية ربط واضحة لـ `GlobalErrorController.show(...)` للأخطاء العامة (الشبكة، الخادم، الصلاحيات، انتهاء الجلسة) مع إتاحة معالجة الأخطاء الحقلية داخل الشاشة.
  4. تحديث `SalesNoticeBanner` لعرض رمز الخطأ و`correlation_id` (مع إمكانية نسخه) بشكل واضح ومترجم للعربية والإنجليزية.
  5. كتابة اختبارات وحدة لـ `mapDioError()` تغطي `400`, `401`, `403`, `404`, `409`, `422`, `500` مع `correlation_id`.
- **الاعتماديات:** `P1-01`.
- **معايير القبول:**
  - [x] استخراج `code` و`message` و`correlation_id` من جسم الاستجابة والترويسات في `mapDioError()`.
  - [x] تصنيف مستقل ومختبر لأخطاء `403`, `409`, `422`.
  - [x] ظهور التنبيه الفعلي عبر `GlobalErrorController` و`SalesNoticeBanner` عند حدوث خطأ عام، ونجاح الاختبارات.
  - **اعتماد التنفيذ:** معتمدة بتاريخ `2026-12-17` بعد اجتياز اختبارات الشبكة واختبار عرض التنبيه. سجل الأدلة: [`ARD-P1-05.md`](../../ard/ARD-P1-05.md).
- **ملاحظة التوازي:** تشترك مع `P1-06` في `lib/core/network/`؛ تُنفذ `P1-05` قبل `P1-06` أو بتنسيق مباشر عبر منسق الشبكة.

---

### `P1-06` — ضبط سياسة إعادة المحاولة (`RetryInterceptor`) وسلامة `Idempotency`

- **المشكلة التي تحلها:** قيام [`RetryInterceptor`](../../../lib/core/network/interceptors/retry_interceptor.dart) بإعادة محاولة جميع الطلبات (بما فيها `POST` و`PATCH`) تلقائيًا حتى 3 مرات عند Timeout أو 5xx، مما يخالف `NFR-004` ويعرض العمليات المالية لخطر التكرار عند نتائج غير مؤكدة.
- **الهدف الذي تحققه:** قصر إعادة المحاولة التلقائية على طرق القراءة الآمنة (`GET`, `HEAD`, `OPTIONS`)، ومنع إعادة إرسال أوامر الكتابة غير المؤكدة تلقائيًا إلا وفق سياسة صريحة ومثبتة بمفتاح `Idempotency-Key` في حالات محددة ومختبرة.
- **نطاق المهمة:** يشمل `RetryInterceptor` واختبارات الاعتراضات في `test/core/network/`؛ ولا يشمل تعديل منطق توليد `Idempotency-Key` داخل `sales_api` إلا عند اكتشاف نقص موثق.
- **خطوات التنفيذ:**
  1. تعديل `_shouldRetry` في `RetryInterceptor` للتحقق من `requestOptions.method` أولًا: السماح بإعادة المحاولة التلقائية فقط للطرق الآمنة (`GET`, `HEAD`, `OPTIONS`).
  2. لأوامر الكتابة (`POST`, `PUT`, `PATCH`, `DELETE`): عدم إعادة المحاولة تلقائيًا عند `receiveTimeout` أو `500`/`502`/`504`، وإرجاع خطأ صريح يوضح أن النتيجة غير مؤكدة ويتطلب التحقق قبل إعادة الإرسال (وفق `NFR-004`).
  3. في حالة `connectionError` (فشل الاتصال قبل إرسال الطلب) فقط، توثيق السياسة المعتمدة (إما المنع التام للكتابة أو السماح المشروط بوجود `Idempotency-Key` مثبت).
  4. كتابة اختبارات وحدة باستخدام Mock Adapter تثبت عدم تكرار `POST`/`PATCH` عند `receiveTimeout` أو `500`، وتكرار `GET` وفق الـ Backoff.
- **الاعتماديات:** `P1-01` (ويُفضّل تنسيقها بعد `P1-05` لتفادي تعارض ملفات الشبكة).
- **معايير القبول:**
  - [x] عدم إعادة محاولة `POST`/`PATCH`/`DELETE` تلقائيًا عند `receiveTimeout` أو `5xx`.
  - [x] استمرار إعادة المحاولة التلقائية لطلبات `GET` الآمنة ضمن الحد المحدد.
  - [x] نجاح اختبارات `RetryInterceptor` والمراجعة المستقلة (`G6` — مهمة معالجة آثار خارجية وتكرار).
  - **اعتماد التنفيذ:** معتمدة بتاريخ `2026-12-17` بعد اجتياز اختبارات إعادة المحاولة ومراجعة G6. سجل الأدلة: [`ARD-P1-06.md`](../../../archive/ard/ARD-P1-06.md).

---

### `P1-07` — استبدال `double` بتمثيل عشري دقيق واشتقاق `CurrencyPlaces` ديناميكيًا

- **المشكلة التي تحلها:** استخدام `double` في الحسابات والنماذج المالية بالشاشات (مثل `PricingSimulatorScreen`)، وتثبيت `decimalPlaces = 2` في [`SalesMonetaryField`](../../../lib/core/widgets/sales_monetary_field.dart) و`PricingLineGrid` (و`3` في `quotations_screen.dart`) بدل اشتقاقها من العملة (`CurrencyPlaces`: 0 أو 2 أو 3).
- **الهدف الذي تحققه:** توفير أداة حساب وتنسيق عشري دقيقة (Exact Decimal / Minor Units) متوافقة مع قيم `String` في `sales_api`، واشتقاق عدد المنازل العشرية تلقائيًا من رمز العملة.
- **نطاق المهمة:** يشمل إنشاء `lib/core/utils/decimal_money.dart` و`lib/core/utils/currency_places.dart` وتحديث `SalesMonetaryField` (و`SalesNumericText` إن لزم) لقبول `currencyCode` أو `decimalPlaces` المشتق؛ ولا يشمل إعادة كتابة شاشات الأعمال (`P3`).
- **خطوات التنفيذ:**
  1. اعتماد تمثيل عشري دقيق (`package:decimal` أو `BigInt` بالوحدات الصغرى مع تحويل نصي موثق) يطابق متطلبات الدقة في `sales_backend`.
  2. إنشاء `CurrencyPlaces.placesFor(String currencyCode)` وفق جدول العملات المعتمد في وثائق التوطين (مثل `YER/USD/SAR = 2`، `KWD/BHD/OMR = 3`، `JPY = 0`، إلخ).
  3. تحديث `SalesMonetaryField` ليقبل `currencyCode` اختياريًا ويشتق منه `decimalPlaces` تلقائيًا مع الحفاظ على التوافق المؤقت حتى استكمال `P3`.
  4. كتابة اختبارات وحدة شاملة للحسابات العشرية (جمع، ضرب، خصم، ضريبة، تقريب، حدود سالبة/صفرية) ومنازل العملات.
- **الاعتماديات:** `P1-01`.
- **معايير القبول:**
  - [x] وجود مكتبة مساعدة موثقة للحساب العشري الدقيق دون استخدام `double` في الحسابات المالية.
  - [x] اشتقاق `decimalPlaces` في `SalesMonetaryField` من `CurrencyPlaces` عبر اختبارات وحدة تثبت حالات 0 و2 و3 منازل.
  - [x] اجتياز اختبارات الوحدة والمراجعة المستقلة (`G6` — منطق مالي).
- **اعتماد التنفيذ:** معتمدة بتاريخ `2026-12-17` بعد اجتياز اختبارات P1-07 والمراجعة المالية المستقلة. سجل الأدلة: [`ARD-P1-07.md`](../../../archive/ard/ARD-P1-07.md).
- **ملاحظة التوازي:** متوازية ضمن `G-P1-B` مع `P1-05`/`P1-06` لكونها في `lib/core/utils/` و`lib/core/widgets/sales_monetary_field.dart`.
