# ARD-P3-09 - Sales Returns Integration

- **الحالة:** معتمدة
- **المهمة:** P3-09
- **التاريخ:** 2026-12-17
- **النطاق:** المرتجعات، دورة الاعتماد والفحص والإكمال، وربط الخادم بمؤشرات الحالة والأخطاء

## القرار

اعتمدت شاشة المرتجعات على `ReturnsController` و`ReturnsRepository`
بدل `SalesReturnRecord.sample` والتحديثات المحلية.

- أزيلت البيانات الثابتة وأضيفت حالات Loading وError وEmpty وSuccess للقائمة والتفاصيل.
- ربطت إنشاء المرتجع واعتماده وفحصه وإكماله بالكنترولر والمستودع.
- أضيفت مفاتيح `Idempotency-Key` لكل أوامر دورة المرتجع.
- أضيفت حوارات تأكيد نهائية للإجراءات الحساسة وحافظت على منع الرفض بسبب GAP-008.
- استخدمت `DecimalMoney` و`CurrencyPlaces` لحقول الكميات في إنشاء المرتجع.
- عالجت الأخطاء و`409` و`422` وعرضت `correlation_id` عند توفره.

## التحقق

- نجح التحليل المركز لملفات التنفيذ والاختبار.
- نجح `flutter test test/screens/sales_returns_screen_test.dart test/application/features/features_controllers_test.dart`.
- يغطي اختبار الكنترولر دورة الإنشاء والاعتماد والفحص والإكمال وجلب التفاصيل.
- تأكد فحص المصدر من عدم وجود `SalesReturnRecord.sample` أو `_sample` أو `double` المالي في `lib/ui/screens/returns/`.
