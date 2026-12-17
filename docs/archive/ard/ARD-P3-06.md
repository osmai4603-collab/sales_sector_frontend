# ARD-P3-06 - Deliveries and Fulfillment Integration

- **الحالة:** معتمدة
- **المهمة:** P3-06
- **التاريخ:** 2026-12-17
- **النطاق:** التسليم الجزئي والكلي، تنفيذ الأمر، ومفاتيح عدم تكرار العمليات

## القرار

اعتمدت شاشة تسجيل التسليم على البيانات الفعلية من `OrdersController`
وعلى تسجيل التسليم عبر `FulfillmentController` و`FulfillmentRepository`.

- أزيلت `DeliveryOrderData.sample()` ومسار التحديث المحلي للتسليم.
- جلبت بنود أمر البيع المؤكد وحالات الكميات المتبقية من الخادم.
- استخدمت `DecimalMoney` لمقادير الأمر والتسليم والمتبقي دون أي حساب مالي بـ `double`.
- نفذت التسليم الجزئي والكلي عبر `POST /orders/{id}/deliveries`.
- استخدمت `RequestContext(idempotencyKey: generateIdempotencyKey())` لمنع تكرار التسجيل.
- أظهرت حالات التحميل والفراغ والأخطاء، بما فيها رسائل الخادم و`correlation_id`.
- احتفظت بتأكيد الشاشة الحتمي قبل إرسال التسجيل النهائي.

## التحقق

- نجح `flutter test test/ui/screens/deliveries/delivery_recording_screen_test.dart`.
- نجح `flutter analyze lib/ui/screens/deliveries/delivery_recording_screen.dart lib/application/features/fulfillment/fulfillment_controller.dart test/ui/screens/deliveries/delivery_recording_screen_test.dart`.
- تأكد فحص المصدر من عدم وجود `DeliveryOrderData.sample()` في مسار التسليم.
- نجح فحص مصدر قبول P3-06 وتحديث سجل الخطة.

## الاعتماد

اعتمدت P3-06 في سجل الخطة التنفيذية بعد اجتياز تكامل التسليم الجزئي والكلي والاختبارات والفحص المصدرية.
