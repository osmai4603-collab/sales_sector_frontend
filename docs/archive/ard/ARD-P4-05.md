# ARD-P4-05 - CI/CD Production Readiness Gate

- **الحالة:** معتمدة
- **المهمة:** P4-05
- **التاريخ:** 2026-12-17
- **النطاق:** بوابة CI/CD، التحليل الساكن، اختبارات الحزمة والتطبيق، وبناء Web Release

## القرار

أُنشئ سير عمل GitHub Actions في `.github/workflows/ci.yml` لتشغيل البوابات الآلية
على `push` و`pull_request` لفروع `main` و`master`، مع منع دمج نتائج فاشلة عبر
الانتظار ونجاح جميع الخطوات.

يتضمن السير العمل:

- تثبيت Flutter 3.44.6 ودقة الاعتماديات عبر cache.
- `flutter pub get` للتطبيق ولحزمة `packages/sales_api`.
- `flutter analyze --fatal-infos` للتحليل الصارم دون أخطاء أو تحذيرات أو infos.
- `flutter test` لحزمة `sales_api`.
- `flutter test` للتطبيق كاملًا.
- `flutter build web --release` بقيم تجريبية غير سرية لـ `APP_ENV=prod`
  و`API_BASE_URL=https://api.example.com`.

عُزلت الأصول المرجعية في `stitch_arabic_enterprise_o2c_system/` من التحليل،
لأنها ليست مصدر تطبيق Flutter إنتاجيًا، وأُصلحت سلسلة Authorization في
`AuthInterceptor` لتُنتج رأسًا صحيحًا `Bearer ...` دون دمج literals.

ملف التهيئة لا يحتوي أي مفاتيح أو أسرار؛ متغيرات البيئة تُمرر كقيم تجميع عامة،
ويُختبر رفض بناء الإطلاق لقيم الإنتاج غير المكتملة في `AppConfig` واختباراته.

## التحقق

تم التحقق قبل الاعتماد بالأوامر التالية:

```bash
/home/osm/.development/flutter/bin/flutter pub get
/home/osm/.development/flutter/bin/flutter analyze --fatal-infos
/home/osm/.development/flutter/bin/flutter test
cd packages/sales_api
/home/osm/.development/flutter/bin/flutter pub get
/home/osm/.development/flutter/bin/flutter test
/home/osm/.development/flutter/bin/flutter build web --release \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://api.example.com
```
