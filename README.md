# Sales Sector Frontend

واجهة قطاع المبيعات لنظام Cashflow — مبنية بـ Flutter وتغطي دورة البيع من
العميل حتى التحصيل (Order-to-Cash).

## المتطلبات

- Flutter `3.44.x` (Dart `3.12.x`) أو أحدث.
- خادم `sales_backend` يعمل محلياً (افتراضياً على `http://127.0.0.1:8080`).

## التهيئة والتشغيل

```bash
flutter pub get
flutter run -d chrome \
  --dart-define=APP_ENV=dev \
  --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

يمكن تغيير عنوان الخادم دون تعديل الكود عبر `--dart-define=API_BASE_URL=...`،
أو عند البناء:

```bash
flutter build web --release \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL=https://sales.example.com
```

## فحوصات الجودة

```bash
flutter analyze
flutter test
```

## بنية المشروع

```
lib/
├── app/                    # جذر التطبيق وواجهة البدء
├── core/
│   ├── di/                 # حاوية الاعتماديات (get_it)
│   ├── network/            # عميل الشبكة، الاعتراضات، الجلسة، تخزين الرمز
│   ├── themes/             # رموز التصميم والثيمات (فاتح/داكن، قياسي/مضغوط)
│   └── widgets/            # مكوّنات نظام التصميم القابلة لإعادة الاستخدام
└── main.dart               # نقطة الدخول
packages/
└── sales_api/              # حزمة الأنواع والعقود الخاصة بواجهة الـ API
```

## نظام التصميم

نظام التصميم مبني على `sales_backend/docs/ux/design.md` ومكوّن من ثلاث طبقات:

1. **رموز التصميم** في `lib/core/themes/design_tokens.dart`:
   - ألوان دلالية فاتحة وداكنة (`SalesColors.light` / `SalesColors.dark`) مطابقة
     لجدول الرموز المتحقق منه `UX-VAL-011`، بما في ذلك
     `borderControl` الإلزامي للعناصر التفاعلية و`focusRing`.
   - أحجام الخطوط والأدوار: `type.display` و`type.heading` و`type.body`
     و`type.label` و`type.caption` و`type.numeric` (أرقام جدولية واتجاه LTR).
   - مسافات 4/8/12/16/24/32/48، أنصاف أقطار 6px للعناصر و9999px للشارات،
     وأبعاد التخطيط (شريط جانبي 250px، Rail 64px، شريط علوي 56px، حد أقصى
     1440px).
   - كثافتان: `SalesDensity.standard` و`SalesDensity.compact` لصفوف الجداول
     عالية الكثافة، مع حركة وظيفية 150–200ms تحترم تقليل الحركة.
2. **الثيم** في `lib/core/themes/sales_core_theme.dart`: يبني `ThemeData` فاتحاً
   وداكناً وكثيفاً من الرموز نفسها (أزرار، حقول، جداول، حوارات، تنقّل،
   شارات، تبويبات، إشعارات، وتركيز لوحة المفاتيح).
3. **المكوّنات** في `lib/core/widgets/`:
   - `SalesStatusBadge`: شارة حالة بأيقونة ونص دائماً، وليست لوناً فقط.
   - `SalesNumericText`: مبالغ وأرقام جدولية باتجاه LTR داخل واجهة RTL.
   - `SalesNoticeBanner`: رسالة خطأ/مانع مع `correlation_id` قابل للنسخ.
   - `SalesActionButton`: زر أساسي/ثانوي/هدّام بحالات تحميل وتعطيل مع سبب.
   - `SalesMonetaryField`: حقل عشري LTR يرفض التقريب ويوحّد الأرقام العربية.
   - `SalesConfirmDialog`: تأكيد العمليات غير القابلة للتراجع.
   - `SalesDirectionalIcon`: يعكس الأيقونات الاتجاهية في RTL فقط.

للوصول إلى الرموز داخل أي واجهة:

```dart
final tokens = SalesThemeTokens.of(context);
Container(
  padding: EdgeInsets.all(tokens.spacing.medium),
  decoration: BoxDecoration(
    color: tokens.colors.bgSurface,
    borderRadius: tokens.radii.controlRadius,
    border: Border.all(color: tokens.colors.borderControl),
  ),
  child: const SalesStatusBadge(
    label: 'Confirmed',
    tone: SalesStatusTone.success,
  ),
);
```

## ملاحظات معمارية

- `packages/sales_api` يطابق عقد `sales_backend/docs/openapi/v1/openapi.yaml`
  بالكامل: موديلات لكل كيان (العملاء، الكتالوج، التسعير، العروض، الأوامر،
  التسليمات، الفواتير، المدفوعات، المرتجعات، التقارير) وواجهة API مستقلة لكل
  وحدة، مع دعم ترويسات النطاق ومفتاح الـ Idempotency.
- `SalesNetworkApi` ينفّذ عقد `NetworkAPI` القادم من `sales_api` ويعيد نتائج
  من نوع `ApiResult<T>` بدلاً من رفع استثناءات الـ `DioException`.
- `TokenStorageProvider` يحفظ رمز الـ JWT في `SharedPreferences` ويضيفه
  كترويسة `Authorization: Bearer ...` عبر `AuthInterceptor`.
- `SessionController` يبث أحداث انتهاء/استعادة/تسجيل الخروج للجلسة.
- الواجهة تدعم العربية (RTL، الافتراضية) والإنجليزية (LTR) مع وضع فاتح وداكن.
