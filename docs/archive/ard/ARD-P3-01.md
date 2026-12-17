# ARD-P3-01 - تكامل وحدة العملاء

- **الحالة:** معتمدة
- **المهمة:** P3-01
- **التاريخ:** 2026-12-17
- **النطاق:** Customers Screen والتكامل مع CustomersController وCustomersRepository

## القرار

اعتمد تكامل شاشة العملاء عبر الـ Controller والمستودع دون أي بيانات تجريبية في مسار الإنتاج.

- حقن `CustomersController` مع دعم تمريره للاختبارات.
- إزالة `_sampleCustomers` و`widget.customers`.
- ربط تحميل القائمة والتفاصيل والبحث والتصفية والترقيم.
- ربط إنشاء العميل وتغيير الحالة باستدعاءات الخادم ومنع الإرسال المزدوج.
- عرض حالات Loading/Error/Empty/Success، مع عرض `correlation_id` للأخطاء الخادمية.
- تحديث اختبارات الشاشة باستخدام `FakeCustomersRepository`.

## القيود الموثقة

- واجهة HTTP لا تكشف حاليًا عملية `UpdateCustomer` لتعديل حقول ملف العميل.
- عمق الائتمان وحدود/أرصدة الائتمان غير موجودة في نموذج `CustomerProfile` الحالي،
  لذلك لم تُعرض قيم مالية وهمية أو تُنفّذ حسابات محلية.
- تغيير حالة العميل معتمد عبر `PATCH /api/v1/customers/{id}/status`.

هذه القيود موثقة في متطلبات واجهات المستخدم ولا ينبغي استبدالها بحفظ محلي أو واجهات مصطنعة.

## التحقق

- نجح `flutter test test/customers_screen_test.dart`: 3 اختبارات ناجحة.
- نجح `flutter analyze lib/ui/screens/customers lib/application/features/customers test/customers_screen_test.dart`: بلا مشاكل.
- تأكد فحص المصدر من عدم وجود `_sampleCustomers` أو GAP أو بيانات عملاء ثابتة في مجلد شاشة العملاء.
- نجح `git diff --check`.

## نتيجة القبول

- [x] خلو مجلد شاشة العملاء من `_sampleCustomers` والبيانات الثابتة.
- [x] تكامل القائمة والتفاصيل والإنشاء وتغيير الحالة عبر الخادم.
- [x] حالات Loading/Error/Empty/Success ومعالجة الأخطاء المزدوجة.
- [x] اختبارات Widget و`flutter analyze`.
- [x] عدم وجود تعديل العميل كحفظ محلي؛ القيد الخلفي موثق بوضوح.
