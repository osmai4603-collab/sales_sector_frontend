# ARD-P3-07 - Invoicing Integration

- **الحالة:** معتمدة
- **المهمة:** P3-07
- **التاريخ:** 2026-12-17
- **النطاق:** الفوترة والإشعارات الدائنة والمدينة وإصدار الفواتير واعتمادها وترحيلها

## القرار

اعتمدت شاشة الفوترة على `InvoicingController` و`InvoicingRepository`
بدل نماذج البيانات الثابتة والتحديثات المحلية.

- أزيلت `SalesInvoice.samples()` ومسار البيانات التجريبية من شاشة الفوترة.
- حُولت حقول الأسعار والإجماليات والضريبة والأرصدة المتبقية إلى `DecimalMoney`.
- اشتقت المنازل العشرية ديناميكيًا بواسطة `CurrencyPlaces`.
- ربطت القائمة والتفاصيل والإصدار والترحيل والإشعارات الدائنة والمدينة بالكنترولر والمستودع.
- طبقت منع التكرار عبر رسائل حالة الأوامر وحارس الطلبات المزدوجة.
- حفظت فصل الواجبات لمنع المنشئ من اعتماد فاتورته والترحيل بها.
- عالجت أخطاء الخادم و`409` و`422` وعرضت `correlation_id` عند توفره.

## التحقق

- نجح `flutter analyze lib/ui/screens/invoicing lib/application/features/invoicing lib/application/mappers/invoicing_mapper.dart lib/application/models/view_models.dart test/invoicing_screen_test.dart`.
- نجح `flutter test test/invoicing_screen_test.dart` بجميع الاختبارات الستة.
- تأكد فحص المصدر من عدم وجود `SalesInvoice.samples()` أو `double` المالي في `lib/ui/screens/invoicing/`.
- نجح فحص `git diff --check`.

## الاعتماد

اعتمدت P3-07 في سجل الخطة التنفيذية بعد اجتياز التكامل والاختبارات والفحص المصدرية.
