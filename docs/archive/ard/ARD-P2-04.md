# ARD-P2-04 - Application Feature Controllers

- **الحالة:** معتمدة
- **المهمة:** P2-04
- **التاريخ:** 2026-12-17
- **النطاق:** Controllers لوحدات الأعمال العشر وربطها في GetIt

## القرار

اعتمدت طبقة `lib/application/features/<module>/` كطبقة حالة موحدة تستخدم
المستودعات ومحوّلات P2-03 ونواة P2-02.

- لكل وحدة Controller واحد مرتبط بمستودعها الفعلي.
- القراءة تدعم القوائم والنتائج الفارغة والفشل والتفاصيل وفق العقد الموحد.
- الكتابة تستخدم `runCommand`/`runCommandState` لمنع الإرسال المزدوج وتحديث
  الحالة أو إعادة تحميل القائمة بعد النجاح.
- تسجل الـ 10 Controllers كـ `registerFactory` في `_registerControllers`.

## الوحدات المغطاة

Customers، Catalog، Pricing، Quotations، Orders، Fulfillment،
Invoicing، Payments، Returns، Reports.

## التحقق

- اختبارات الحالات الفارغة وتهيئة Controllers في
  `test/application/features/features_controllers_test.dart`.
- اختبار تسجيل مستودعات وControllers في GetIt في
  `test/repositories/repositories_di_test.dart`.
- نجح `flutter analyze` على ملفات P2-04 واختباراتها دون مشاكل.
- نجحت مجموعة `test/application` مع اختبار DI للمستودعات: 27 اختبارًا ناجحًا.
- اعتمدت المهمة في سجل التنفيذ بعد تحقق اكتمال الـ 10 Controllers والـ 10 تسجيلات.
