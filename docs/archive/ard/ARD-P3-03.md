# ARD-P3-03 - Pricing Integration

- **الحالة:** معتمدة
- **المهمة:** P3-03
- **التاريخ:** 2026-12-17
- **النطاق:** محاكي التسعير، قواعد العملة، وربط العملاء والأصناف والحساب بالخادم

## القرار

اعتمدت شاشة محاكي التسعير كمسار تكامل حقيقي عبر `PricingController`
و`PricingRepository` دون حساب ضريبة أو خصم أو إجمالي محلي.

- ربطت اختيار العميل ببيانات `CustomersController` واستخدام عملة العميل الافتراضية.
- ربطت اختيار الأصناف ببيانات `CatalogController` وأزيلت الأصناف النموذجية الثابتة.
- حولت الكمية وسعر الوحدة ونسبة الخصم إلى `DecimalMoney`.
- اشتقت المنازل العشرية من `CurrencyPlaces.placesFor(currency)`.
- أرسل السطور وبيانات الخصم إلى `PricingRepository.quote` واعرض فقط النتيجة المعتمدة من الخادم.
- أضيفت حالات Loading/Failure واعتماد حاجة الخصم وفق نتيجة الخادم.

## التحقق

- نجح `flutter test test/application/features/features_controllers_test.dart test/application/mappers/application_mappers_test.dart`.
- نجح `flutter test test/pricing_screen_test.dart`، موثقًا تحميل العميل والصنف واستدعاء `PricingRepository.quote` وعرض النتيجة المعتمدة من الخادم.
- نجح `flutter analyze lib/ui/screens/pricing lib/application/features/pricing test/application/features/features_controllers_test.dart`.
- تأكد فحص المصدر من عدم وجود `double` أو نسبة ضريبة `5%` أو حساب تقريبي في `lib/ui/screens/pricing/`.
- نجح `git diff --check`.

## الاعتماد

اعتمدت P3-03 في سجل الخطة التنفيذية بعد اجتياز التكامل والاختبارات والتحقق المصدرية.
