# تدقيق نظام التصميم والاتساق (Design System & Cross-Screen Audit)

## 1. جرد نظام التصميم المركزي (`Design Tokens`)

يمتلك المشروع نظام تصميم مركزي متكامل في [design_tokens.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/themes/design_tokens.dart) و[sales_core_theme.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/core/themes/sales_core_theme.dart) يعتمد على `ThemeExtension<SalesThemeTokens>`:

| الفئة | الرموز المعتمدة | حالة الالتزام |
| :--- | :--- | :--- |
| **الألوان (`SalesColors`)** | `bgCanvas`, `bgSurface`, `bgSubtle`, `borderDefault`, `borderControl`, `textPrimary`, `textSecondary`, `actionPrimary`, `onActionPrimary`, `focusRing`, و4 أزواج دلالية (`success`, `warning`, `danger`, `info`) للوضعين الفاتح والداكن. | التزام ممتاز (`99%`)؛ استثناء واحد صلب في `customers_screen.dart:641` (`Colors.black`) واستخدام `borderDefault` على `Chip` في `order_approvals_panel.dart:130`. |
| **المسافات (`SalesSpacing`)** | مقياس `4px`: `extraSmall (4)`, `small (8)`, `smallMedium (12)`, `medium (16)`, `largeMedium (24)`, `large (32)`, `extraLarge (48)`. | التزام عالٍ؛ رُصدت `9` حالات `EdgeInsets.all(24)` / `EdgeInsets.all(16)` صلبة (الرقم يطابق المقياس لكنه غير مربوط بـ `tokens.spacing`). |
| **الزوايا (`SalesBorderRadius`)** | `small (4)`, `medium/control (6)`, `large (12)`, `extraLarge (16)`, `pill (9999)`. | التزام كامل (`100%`)؛ لم تُرصد قيم `BorderRadius.circular` عشوائية. |
| **الطباعة (`SalesTypography`)** | أدوار Material 3 من `displayLarge (32)` إلى `labelSmall (12)` + `numeric (14, tabularFigures)` مع `SalesFonts.fallback` و`SalesFonts.numeric`. | التزام كامل في الأحجام؛ غياب ملفات خطوط عربية مضمنة في `pubspec.yaml` يترك العرض يعتمد على خطوط النظام. |
| **الكثافة والتخطيط (`SalesDensity`, `SalesLayout`)** | `standard` (`controlHeight: 40`) و`compact` (`32`)؛ `maxContentWidth: 1440`, `desktopBreakpoint: 1280`, `narrowBreakpoint: 1024`, `compactBreakpoint: 600`. | التزام عالٍ في `AppShell`؛ بعض الشاشات تستخدم أرقام توقف محلية (`850`, `900`, `1000`, `1600`). |
| **الحركة (`SalesMotion`)** | `fast (150ms)`, `standard (200ms)`, `Curves.easeOut` مع `SalesMotion.resolve` لاختزال الحركة عند `prefers-reduced-motion`. | التزام موثق ومختبر في `a11y_rtl_integration_test.dart`. |

---

## 2. تحليل المكونات المشتركة (`lib/core/widgets/`)

- **`SalesActionButton`:** يوحّد الأزرار الثلاثة (`primary`, `secondary`, `destructive`) مع مؤشر تحميل مدمج و`disabledReason` في `Tooltip` و`Semantics.hint`.
- **`SalesStatusBadge`:** يضمن قاعدة عدم الاعتماد على اللون وحده (`SC 1.4.1`) بإقران الأيقونة والنص دائمًا.
- **`SalesNoticeBanner`:** يدعم `liveRegion: true` ورمز الخطأ ونسخ `correlationId`، لكنه يفرض `minimumSize: Size.square(28)` على زر النسخ (`UID-011`).
- **`SalesConfirmDialog`:** يفرض اسم الفعل التدميري، ويمنع الإغلاق أثناء التحميل عبر `PopScope`.
- **`SalesMonetaryField` & `SalesNumericText`:** يعزلان الأرقام والمبالغ باتجاه `LTR` وأرقام جدولية، مع تحويل الأرقام العربية-الهندية والفاصلة العشرية تلقائيًا.

---

## 3. التناقضات المشتركة عبر الشاشات (`Cross-Screen Consistency`)

1. **اختلاف موضع وحاوية درج الإنشاء (`UID-008`):** `CreateCustomerDrawer` يفتح في `end: 0` بعرض متجاوب وخلفية معتمة، بينما `CreateProductDrawer` يفتح في `start: 0` بعرض ثابت `420px` ودون خلفية معتمة.
2. **تباين الترويسات بين `Wrap` و`Row` (`UID-004`, `UID-006`):** شاشات `SalesReturnsScreen` و`InvoicingScreen` تستخدم `Wrap` فتتكيف بسلاسة، بينما `QuotationsScreen` و`PaymentsScreen` تستخدم `Row` فتنكسر في العرض الضيق أو التكبير.
3. **عرض الجداول (`UID-012`):** `InvoicingScreen` يفرض `tableWidth = 1600.0`، بينما باقي الجداول (`OrderLinesTable`, `Reports`) تستخدم عرض المحتوى الفعلي أو `minWidth: constraints.maxWidth`.
4. **ثبات تعريب حالات الخطأ والفراغ (`UID-009`):** `SalesOrdersScreen` و`QuotationsScreen` تعرضان نصوصًا إنجليزية فقط في حالات الفراغ/الخطأ بعكس بقية الشاشات.
