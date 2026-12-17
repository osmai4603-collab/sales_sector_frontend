# ARD-P4-01 - Sales API and Repository Integration Contracts

- **الحالة:** معتمدة
- **المهمة:** P4-01
- **التاريخ:** 2026-12-17
- **النطاق:** عقود `sales_api`، المستودعات الـ12، واعتراضات الشبكة

## القرار

أضيفت اختبارات عقد موحدة تغطي وحدات `sales_api` الـ11 وواجهتها عبر `SalesClient`
والمستودعات الـ12 المسجلة في طبقة التطبيق. تتحقق الاختبارات من المسارات الفعلية،
طريقة HTTP، رؤوس الأمر وIdempotency، وتحليل JSON عبر نماذج الحزمة.

تغطي اختبارات الشبكة الحالية ربط `AuthInterceptor` و`RetryInterceptor`
وتحويل `mapDioError` إلى الأخطاء الموحدة ونشرها عبر `GlobalErrorController`
للحالات `401` و`403` و`409` و`422` و`500` وحالات Timeout.

## التحقق

- نجحت اختبارات عقود `packages/sales_api/test/api_test.dart`.
- نجح اختبار التكامل `test/integration/network_and_repositories_test.dart`
  لجميع المستودعات الـ12 ومساراتها.
- نجحت اختبارات الاعتراضات ومعالجة الأخطاء في:
  - `test/core/network/auth_interceptor_test.dart`
  - `test/core/network/retry_interceptor_test.dart`
  - `test/core/network/network_error_test.dart`
  - `test/core/auth/auth_service_test.dart`
- نجح التسجيل المتكرر والتكامل لـ12 مستودعاً في
  `test/repositories/repositories_di_test.dart`.

## أوامر التشغيل

```bash
/home/osm/.development/flutter/bin/flutter test \
  packages/sales_api/test/api_test.dart \
  test/integration/network_and_repositories_test.dart

/home/osm/.development/flutter/bin/flutter test \
  test/core/network/auth_interceptor_test.dart \
  test/core/network/retry_interceptor_test.dart \
  test/core/network/network_error_test.dart \
  test/core/auth/auth_service_test.dart \
  test/repositories/repositories_di_test.dart \
  test/repositories/repositories_result_test.dart
```

## الاعتماد

اعتمدت P4-01 بعد نجاح اختبارات العقود والتكامل، وتوثيق مسارات الـ12 مستودعاً
وحالات أخطاء الشبكة بعقود الواجهة الفعلية.
