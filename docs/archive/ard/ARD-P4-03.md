# ARD-P4-03 - Failure, Idempotency and Currency Precision

- **الحالة:** معتمدة
- **المهمة:** P4-03
- **التاريخ:** 2026-12-17
- **النطاق:** مرونة عمليات الكتابة المالية، الحماية من التكرار، ودقة العملات 0 و2 و3 منازل

## القرار

منعت عمليات الكتابة غير الآمنة في `RetryInterceptor` من إعادة الإرسال التلقائي،
بما فيها `POST` عند `receiveTimeout` و`connectionError` و`503`.

عند فشل نتيجة كتابة غير مؤكدة، يحتفظ الاعتراض بعلامات
`uncertain_result` و`requires_verification` لكي يعرض التطبيق للمستخدم خيار
التحقق من السجل قبل محاولة جديدة بدلاً من إرسال الطلب مجدداً.

أُنشئت اختبارات مرونة ودقة منفصلة وفق نطاق P4-03، مع اختبارات النقر المزدوج
والاعتمادات القائمة على `BaseCubit.runCommand` ومفاتيح Idempotency.

## التحقق

- نجح `test/resilience/failure_and_idempotency_test.dart`:
  - عدم تكرار `POST` عند Receive Timeout وConnection Error و503.
  - تحويل الأخطاء إلى Timeout/Network/UncertainResult.
  - إرسال دفعة واحدة عند النقر المزدوج.
  - منع تكرار الاعتماد عند استخدام مفتاح تشغيل واحد.
- نجح `test/resilience/currency_precision_test.dart`:
  - JPY بلا منازل عشرية.
  - YER/USD بمكانين.
  - KWD/OMR بثلاثة منازل.
  - الحسابات والجمع والتقريب والتحويلات دون استخدام `double` للعملات.
- نجحت اختبارات الاعتراضات:
  - `test/core/network/retry_interceptor_test.dart`.

## أوامر التشغيل

```bash
/home/osm/.development/flutter/bin/flutter test \
  test/resilience/failure_and_idempotency_test.dart \
  test/resilience/currency_precision_test.dart \
  test/core/network/retry_interceptor_test.dart
```

## الاعتماد

اعتمدت P4-03 بعد نجاح اختبارات عدم تكرار عمليات الكتابة وفشل النطاق الشبكي،
واختبارات النقر المزدوج، وإثبات دقة الحسابات للعملات ذات 0 و2 و3 منازل.
