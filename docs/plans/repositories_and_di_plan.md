# خطة بناء طبقة المستودعات (Repositories) وحقنها في حاوية الاعتماديات

## 1. نظرة عامة على الوضع الحالي

- تحتوي حزمة [`sales_api`](../../packages/sales_api/lib/sales_api.dart) على [`SalesClient`](../../packages/sales_api/lib/src/sales_client.dart) الذي يوفر 11 وحدة API مكتوبة الأنواع:
  - `CustomersApi` (`customers`)
  - `CatalogApi` (`catalog`)
  - `PricingApi` (`pricing`)
  - `QuotationsApi` (`quotations`)
  - `OrdersApi` (`orders`)
  - `FulfillmentApi` (`fulfillment`)
  - `InvoicingApi` (`invoicing`)
  - `PaymentsApi` (`payments`)
  - `ReturnsApi` (`returns`)
  - `ReportsApi` (`reports`)
  - `ObservabilityApi` (`observability`)
  - بالإضافة إلى دوال المصادقة (`login`, `logout`, `refreshToken`) في `SalesClient`.
- تتوفر أنواع النتائج والأخطاء مسبقاً في [`network_result.dart`](../../packages/sales_api/lib/src/network/network_result.dart) (`ApiResult<T>`, `ApiSuccess<T>`, `ApiFailure<T>`) و[`network_error.dart`](../../packages/sales_api/lib/src/network/network_error.dart) (`ApiError`).
- حاوية الاعتماديات (`GetIt`) مهيأة في [`injection.dart`](../../lib/core/di/injection.dart) وتسجل حالياً `SharedPreferences` و`SalesTheme` و`SessionController` و`TokenProvider` و`NetworkConfig` و`NetworkAPI` و`SalesClient`.
- لا توجد حالياً طبقة مستودعات تحت `lib/`، وتعتمد الشاشات في `lib/ui/screens/` على بيانات محلية أو مؤقتة.

---

## 2. مراحل التنفيذ

### المرحلة الأولى: تأسيس طبقة المستودعات الأساسية

1. إنشاء مجلد `lib/repositories/` ليضم واجهات المستودعات وتنفيذاتها.
2. اعتماد مبدأ فصل الواجهة عن التنفيذ (`abstract interface class` مع `...RepositoryImpl`) لتسهيل الاستبدال والاختبار (`Mocking`/`Faking`).
3. الاستفادة من `ApiResult<T>` و`ApiError` كعقد موحد للاستجابات والأخطاء، وإضافة مساعد مشترك (`BaseRepository` أو دوال مساعدة) عند الحاجة لتوحيد معالجة الأخطاء أو تنسيقها لطبقة الحالة (`Bloc`/`Cubit`).

### المرحلة الثانية: بناء المستودعات لكل وحدة في `SalesClient`

إنشاء مستودع مستقل لكل وحدة API، مع ملف تصدير موحد `lib/repositories/repositories.dart`:

| المستودع | التنفيذ | الاعتمادية الرئيسية |
| :--- | :--- | :--- |
| `AuthRepository` | `AuthRepositoryImpl` | `SalesClient` (`login`, `logout`, `refreshToken`) |
| `CustomersRepository` | `CustomersRepositoryImpl` | `CustomersApi` |
| `CatalogRepository` | `CatalogRepositoryImpl` | `CatalogApi` |
| `PricingRepository` | `PricingRepositoryImpl` | `PricingApi` |
| `QuotationsRepository` | `QuotationsRepositoryImpl` | `QuotationsApi` |
| `OrdersRepository` | `OrdersRepositoryImpl` | `OrdersApi` |
| `FulfillmentRepository` | `FulfillmentRepositoryImpl` | `FulfillmentApi` |
| `InvoicingRepository` | `InvoicingRepositoryImpl` | `InvoicingApi` |
| `PaymentsRepository` | `PaymentsRepositoryImpl` | `PaymentsApi` |
| `ReturnsRepository` | `ReturnsRepositoryImpl` | `ReturnsApi` |
| `ReportsRepository` | `ReportsRepositoryImpl` | `ReportsApi` |
| `ObservabilityRepository` | `ObservabilityRepositoryImpl` | `ObservabilityApi` |

### المرحلة الثالثة: حقن المستودعات في حاوية الاعتماديات (`GetIt`)

1. تحديث [`injection.dart`](../../lib/core/di/injection.dart) بإضافة دالة مساعدة `_registerRepositories(GetIt getIt)` تُستدعى في نهاية `configureDependencies(...)` بعد تسجيل `SalesClient`.
2. تسجيل كل مستودع كـ `LazySingleton` مع التحقق المسبق عبر `if (!getIt.isRegistered<...>())` للحفاظ على أمان إعادة الاستدعاء في الاختبارات وHot Restart:
   - مثال: `getIt.registerLazySingleton<CustomersRepository>(() => CustomersRepositoryImpl(getIt<SalesClient>().customers));`
   - لـ `AuthRepository`: يمرر `getIt<SalesClient>()` مباشرة.
3. إتاحة استبدال أي مستودع بسهولة في بيئة الاختبارات قبل أو عبر `configureDependencies(locator: ...)`.

### المرحلة الرابعة: الاختبار والتحقق

1. **اختبارات الوحدة للمستودعات**: إضافة اختبارات تحت `test/repositories/` تغطي حالات `ApiSuccess` و`ApiFailure` لكل مستودع باستخدام نسخ وهمية (`Fake`/`Mock`) من `SalesClient` أو وحدات الـ API.
2. **اختبار حاوية الاعتماديات**: التحقق من أن `configureDependencies` تسجل جميع المستودعات الـ 12 بنجاح ويمكن استرجاعها عبر `sl<XRepository>()` دون أخطاء أو تكرار.
3. **التحقق الشامل**:
   - تشغيل `flutter analyze` للتأكد من خلو الكود من التحذيرات والأخطاء.
   - تشغيل `flutter test` للتأكد من نجاح جميع الاختبارات.

---

## 3. الخطوة التالية بعد الاعتماد

بعد اكتمال بناء المستودعات وحقنها في `GetIt`، يتم ربط وحدات إدارة الحالة (`Bloc`/`Cubit`) وشاشات `lib/ui/screens/` بالمستودعات عبر `sl<XRepository>()` واستبدال البيانات الوهمية تدريجياً.
