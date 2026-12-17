# ARD-P3-04 - Quotation Integration

- **الحالة:** معتمدة
- **المهمة:** P3-04
- **التاريخ:** 2026-12-17
- **النطاق:** شاشة عروض الأسعار، دورة العرض، `QuotationsController`، المستودع، والعملات العشرية

## القرار

اعتمدت تكامل عروض الأسعار عبر `QuotationsController` و`QuotationsRepository`
وأزيلت البيانات التجريبية ومسارات العرض المحلية المؤقتة من شاشة الإنتاج.

- ربطت شاشة العروض بتحميل القائمة والحالة التفصيلية عبر الخادم.
- أزيلت `_sampleQuotations()` والحسابات المحلية باستخدام `double` ونسبة ضريبة ثابتة.
- اشتقت المنازل العشرية لجميع مبالغ العرض من `CurrencyPlaces.placesFor(currency)`.
- استخدمت `DecimalMoney` للكمية والسعر والإجماليات.
- أضيفت إنشاء العرض وتعديل بنوده وإرساله ورفضه وإلغائه وتأكيده وتحويله إلى أمر بيع إلى Controller والمستودع وحزمة API.
- أضيفت حالات التحميل والفراغ والأخطاء ومنع تكرار الأوامر وعرض الرسائل وأخطاء الخادم و`correlation_id` عند توفره.
- عالجت مسارات الأخطاء 409/422 ضمن حالات أمر Controller والواجهة.

## التحقق

- نجح `flutter test test/application/features/features_controllers_test.dart test/quotations_screen_test.dart`.
- نجح اختبار Fake Repository لدورة إنشاء وتأكيد وتحويل العرض إلى أمر بيع.
- نجحت اختبارات الشاشة للحالات والتواريخ وحارس التنقل.
- نجح `flutter analyze lib/ui/screens/quotations lib/application/features/quotations lib/repositories/quotations_repository.dart packages/sales_api/lib/src/api/quotations_api.dart test/quotations_screen_test.dart test/application/features/features_controllers_test.dart`.
- تأكد فحص المصدر من عدم وجود `_sampleQuotations()` أو `double` أو `decimalPlaces: 3` ثابت أو نسبة ضريبة ثابتة في مجلد عروض الأسعار.
- نجح `git diff --check`.

## النطاق الخلفي المتبقي

مسارات Backend الفعلية لإرسال العرض وإلغائه ورفضه وتحويله قد لا تكون مكشوفة في نسخة الخادم الحالية؛ لذلك اختبارات قبول دورة العرض معتمدة عبر Mock/Fake Repository كما نصت المهمة. واجهات Frontend وعمليات Controller جاهزة للربط بالمسارات عند كشفها دون تغيير الشاشة.

## الاعتماد

اعتمدت P3-04 في سجل الخطة التنفيذية بعد اجتياز التكامل والاختبارات والفحص المصدرية.
