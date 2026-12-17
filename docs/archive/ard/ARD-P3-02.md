# ARD-P3-02 - Product Catalog Integration

- **الحالة:** معتمدة
- **المهمة:** P3-02
- **التاريخ:** 2026-12-17
- **النطاق:** تكامل شاشة كتالوج المنتجات مع CatalogController وCatalogRepository

## القرار

اعتمدت شاشة الكتالوج كواجهة أعمال حقيقية تستمد الأصناف والوحدات وتفاصيلها
من الخادم عبر طبقة التطبيق والمستودعات، دون بيانات ثابتة تشغيليًا.

- ربطت شاشة القائمة والتصفية والبحث بحالة `AsyncViewState`.
- ربطت تفاصيل الصنف وبيانات UOM وTaxCode بطلبات الخادم.
- ربطت إنشاء الصنف بـ `CatalogController.create` وحارس الإرسال المزدوج.
- أزيلت جميع بيانات `_sample` و`ProductCatalogItem` الثابتة من `lib/ui/screens/catalog/`.
- ربط الكتالوج ببيانات النوع والفصل والقابلية للبيع القادمة من `SellableItem`.

## التحقق

- نجح اختبارا Widget في `test/catalog_screen_test.dart` لحالة تحميل البيانات،
والتصفية، والDrawer، وحالة Empty.
- نجحت اختبارات Controller وMapper المرتبطة بالكتالوج ضمن مجموعة الاختبارات:
  `test/catalog_screen_test.dart`
  `test/application/features/features_controllers_test.dart`
  `test/application/mappers/application_mappers_test.dart`.
- نجح `flutter analyze lib/ui/screens/catalog test/catalog_screen_test.dart`.
- خلو `lib/ui/screens/catalog/` من `_sample` والبيانات الثابتة وتجميعات `double`
  وحسابات التسعير غير المعتمدة.
- نجح `git diff --check`.

## الاعتماد

اعتمدت P3-02 في سجل الخطة التنفيذية بعد اجتياز معايير القبول الخاصة بالكتالوج.
تبقى P3-03 معتمدة على P3-01 وP3-02 حسب خطة المراحل.
