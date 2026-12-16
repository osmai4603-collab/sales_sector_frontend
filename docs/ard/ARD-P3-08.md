# ARD-P3-08 - Payments and Refunds Integration

- **الحالة:** معتمدة
- **المهمة:** P3-08
- **التاريخ:** 2026-12-17
- **النطاق:** تسجيل المدفوعات والمقدمات وتخصيصها على الفواتير وإصدار الاستردادات

## القرار

اعتمدت شاشة المدفوعات والاستردادات على `PaymentsController` و`PaymentsRepository`
بدل سجل المعاينة المحلي والتحديث بـ `setState`.

- أزيلت `_samplePayments` ومفاتيح `sample-key-*` ونماذج المدفوعات ذات `double`.
- حُولت المبالغ والأرصدة القابلة للاسترداد والتخصيص إلى `DecimalMoney`.
- اشتقت المنازل العشرية بواسطة `CurrencyPlaces`.
- ربطت تسجيل الدفعة والمقدمة والتخصيص والاسترداد بطلبات الخادم.
- أضيفت مفاتيح `Idempotency-Key` فريدة لكل محاولة عملية وحارس منع الإرسال المزدوج.
- عالجت حالات عدم اليقين، وفشل الشبكة، وعرضت تعليمات التحقق من القائمة قبل إعادة الإرسال.
- عالجت أخطاء الخادم و`409` و`422` وعرضت `correlation_id` عند توفره.

## التحقق

- نجح `flutter analyze lib/ui/screens/payments lib/application/features/payments test/screens/payments_screen_test.dart`.
- نجح `flutter test test/screens/payments_screen_test.dart` بجميع الاختبارات الستة.
- تأكد فحص المصدر من عدم وجود `_samplePayments` أو مفاتيح تجريبية أو `double` مالي في `lib/ui/screens/payments/`.

## الاعتماد

اعتمدت P3-08 في سجل الخطة التنفيذية بعد اجتياز التكامل والاختبارات والفحص المصدرية.
