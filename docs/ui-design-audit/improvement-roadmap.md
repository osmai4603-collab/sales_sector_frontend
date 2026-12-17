# خطة المعالجة المقترحة (Improvement Roadmap)

## المرحلة الأولى: المشكلات الحرجة ومانعة الإصدار (`P0` — فوري)

| الإجراء | المشكلة المستهدفة | الملفات المتأثرة | الحل المقترح | الأولوية | الأثر المتوقع | كيفية التحقق من النجاح |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| **1.1** | `UID-001` (`Critical`) | `lib/ui/screens/pricing/pricing_simulator_screen.dart` | استخدام `LayoutBuilder` لتكديس حقلي العميل والصنف عموديًا تحت `600px` مع `isExpanded: true`. | `P0` | إتاحة حاسبة التسعير بالكامل على الهواتف دون تجاوز `356px`. | تشغيل اختبار `360×800` و`320×568` والتحقق من `takeException() == null`. |
| **1.2** | `UID-002` (`High`) | `lib/ui/screens/reports/reports_screen.dart` | إتاحة تمرير الترويسة والتنبيه مع `TabBarView` (مثل `NestedScrollView` أو `CustomScrollView`) وإزالة قيد `maxHeight` الصارم. | `P0` | منع قصّ المحتوى وتجاوز `16px` في عرض `320×568`. | التحقق البصري واختبار `320×568` على جميع تبويبات التقارير الثلاثة. |
| **1.3** | `UID-003` (`High`) | `lib/ui/screens/catalog/product_catalog_screen.dart` | تغليف `SalesNoticeBanner` وحالة الفراغ داخل `SingleChildScrollView` في `_buildListState`. | `P0` | ضمان ظهور رسالة الخطأ وزر "إعادة المحاولة" في `320px` وتكبير `200%`. | محاكاة `AsyncFailure` على `320×568` و`scale=2.0` دون أي `Overflow`. |

---

## المرحلة الثانية: تحسين الجودة والاتساق والاستجابة (`P1` — دورة قريبة)

| الإجراء | المشكلة المستهدفة | الملفات المتأثرة | الحل المقترح | الأولوية | الأثر المتوقع | كيفية التحقق من النجاح |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| **2.1** | `UID-004`, `UID-006` | `quotations_screen.dart`, `payments_screen.dart`, `pricing_simulator_screen.dart`, `customers_screen.dart` | استبدال `Row` الترويسات والأزرار بـ `Wrap`، واعتماد `shrinkWrap: true` للقائمة المدمجة في `CustomersScreen` عند `< 850px`. | `P1` | نجاح جميع الشاشات عند `320px` وعند تكبير النص `200%`. | تشغيل مصفوفة المقاسات وتكبير النص `2.0x` عبر جميع الشاشات العشر. |
| **2.2** | `UID-005` | `lib/ui/layouts/app_top_utility_bar.dart` | تقليص عناصر الشريط العلوي أو نقل مبدل اللغة/المظهر إلى قائمة منسدلة تحت `compactBreakpoint`. | `P1` | منع تجاوز `10px` في الشريط العلوي عند تكبير `200%` على الهواتف. | اختبار `AppTopUtilityBar` في `320×568` و`360×800` مع `scale=2.0`. |
| **2.3** | `UID-007` | `lib/ui/screens/orders/order_approvals_panel.dart` | تغيير `side: BorderSide(color: tokens.colors.borderDefault)` إلى `tokens.colors.borderControl` في `Chip`. | `P1` | رفع تباين حد الشارة إلى `3.32:1` (فاتح) و`3.77:1` (داكن) لتحقيق `SC 1.4.11`. | إعادة التحقق عبر `check_contrast_bridge.py` (`E4`). |
| **2.4** | `UID-008`, `UID-009`, `UID-010` | `product_catalog_screen.dart`, `create_product_drawer.dart`, `sales_orders_screen.dart`, `quotations_screen.dart`, `return_lifecycle_stepper.dart` | توحيد موضع `CreateProductDrawer` في `end: 0` مع Scrim وعرض متجاوب، تعريب النصوص الإنجليزية الثابتة، واستخدام `PositionedDirectional(end: -5)`. | `P1` | اتساق سلوك الأدراج والتوطين والاتجاهية `RTL/LTR` عبر كل المسارات. | مراجعة `E1` وتشغيل `a11y_rtl_integration_test.dart` باللغتين. |

---

## المرحلة الثالثة: التحسينات المتقدمة (`P2` — مجدول)

| الإجراء | المشكلة المستهدفة | الملفات المتأثرة | الحل المقترح | الأولوية | الأثر المتوقع | كيفية التحقق من النجاح |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| **3.1** | `UID-011` | `lib/core/widgets/sales_notice_banner.dart` | إزالة `minimumSize: Size.square(28)` عن زر نسخ `correlationId` للاعتماد على حجم اللمس القياسي للثيم. | `P2` | تحسين قابلية النقر باللمس على Android (`48dp`) وiOS (`44pt`). | فحص `androidTapTargetGuideline` مع `SalesNoticeBanner` يحوي `correlationId`. |
| **3.2** | `UID-012` | `lib/ui/screens/invoicing/invoicing_screen.dart` | تخفيض `tableWidth` الأدنى في `_InvoiceList` من `1600.0` إلى `760.0`. | `P2` | إلغاء التمرير الأفقي غير المبرر على شاشات `1280px` و`1440px`. | فحص لقطة `1280×800` لجدول الفواتير الممتلئ. |
| **3.3** | `UID-013`, `UID-014` | `customers_screen.dart`, `quotations_screen.dart`, `session_expired_modal.dart`, `reports/tabs/*.dart` | استبدال `Colors.black` و`EdgeInsets.all(16/24)` برموز `SalesThemeTokens`. | `P2` | توحيد مصدر الحقيقة في نظام التصميم بنسبة `100%`. | فحص `grep` لغياب القيم الصلبة خارج `design_tokens.dart`. |
