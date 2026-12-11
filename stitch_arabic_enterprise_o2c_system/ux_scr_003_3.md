# التوثيق التقني لشاشة إضافة منتج جديد (`UX-SCR-003 — ProductCatalogCreateDrawer`)

**ملف التنفيذ المصدري (Flutter/Dart):** `flutter/product_catalog_create_drawer_screen.dart`  
**الشاشة المرجعية (HTML):** `screens/product-catalog-create/ProductCatalogCreateDrawer.html`

---

## 1. هدف الشاشة (Screen Objective)

توفر شاشة **إضافة منتج جديد (GAP-002)** تجربة إنشاء صنف جديد داخل كتالوج المنتجات (سواء كان منتجاً مخزنياً أو خدمة) من خلال درج جانبي منزلق (`CreateProductSlideOverDrawer`) يظهر فوق جدول معاينة الكتالوج (`UnderlyingCatalogPreview`). تتيح الشاشة إدخال رمز المنتج (`SKU`)، اسم المنتج، نوع الصنف، وحدة القياس الأساسية (`UOM`)، تحديد قابلية البيع (`isSellable`)، وربط رمز الضريبة (`Tax Code`) مع تطبيق التحقق الإلزامي من وجود رمز ضريبي عند تفعيل خيار البيع، ثم إدراج الصنف الجديد مباشرة في أعلى جدول المعاينة وإطلاق رد النداء الخاص بالحفظ (`onSaveProduct`).

---

## 2. التخطيط العام (Layout Architecture)

تُبنى الشاشة داخل `Directionality` (يتحول تلقائياً بين `TextDirection.rtl` للعربية و`TextDirection.ltr` للإنجليزية) و`Scaffold` بخلفية `palette.canvas`، وتتألف من الطبقات الآتية:

1. **الشريط العلوي الثابت (`ProductCreateTopUtilityBar`)**:
   - يثبت في أعلى `Column` الرئيسي بارتفاع `56px`.
2. **منطقة العمل الوسطى (`Expanded` -> `Stack`)**:
   - **الطبقة الخلفية (`LayoutBuilder` -> `Row`)**:
     - **القائمة الجانبية (`ProductCreateNavigationSidebar`)**: تظهر بعرض `250px` عندما يكون عرض الشاشة `>= 1024px` وتكون حالة `_isSidebarOpen == true`.
     - **معاينة الكتالوج الخلفية (`Expanded` -> `UnderlyingCatalogPreview`)**: تضم `SingleChildScrollView` رأسي بمسافة داخلية `24px` (`ProductCreateSpacing.xl`) و`ConstrainedBox(maxWidth: 1440)` يحتوي على رأس الكتالوج وجدول معاينة المنتجات القابل للتمرير أفقياً (`SingleChildScrollView` أفقي).
   - **طبقة الدرج الجانبي المنزلق (`Positioned.directional`, `top: 0`, `bottom: 0`, `end: 0`)**:
     - يعرض `CreateProductSlideOverDrawer` بعرض ثابت `480px` مثبتاً على حافة النهاية (`end`) وفق اتجاه اللغة، مع ظل جانبي خفيف لفصله بصرياً عن جدول المعاينة.

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Data Models)

تُحقن البيانات في `ProductCatalogCreateDrawerScreen` عبر `ProductCatalogCreateData`:

- **`ProductCreateScopeModel`**: بيانات النطاق التشغيلي (`tenantId`، `companyId`، `userNameAr`، `userNameEn`، و`userInitial`).
- **`ProductCreateNavItemModel`**: عناصر التنقل الجانبي (`id`، التسمية العربية والإنجليزية، والأيقونة).
- **`UomOptionModel`**: خيارات وحدات القياس (`code`، `labelAr`، `labelEn`) مثل `PCS` و`BOX` و`KG`.
- **`CatalogPreviewRowModel`**: صفوف جدول المعاينة (`sku`، `nameAr`، `nameEn`، `category` من نوع `ProductItemCategory`، `taxCode`، و`isSellable`).
- **`CreateProductFormModel`**: نموذج المخرجات عند حفظ المنتج (`sku`، `name`، `category`، `uomCode`، `isSellable`، و`taxCode`).

### ب. شجرة الودجات المستقلة (Widget Tree)

| اسم الودجت | النوع | الوظيفة ومكان التوضع |
| :--- | :--- | :--- |
| `ProductCatalogCreateDrawerScreen` | `StatefulWidget` | الودجت الجذر لإدارة الثيم، اللغة، القائمة الجانبية، حالة فتح الدرج (`_isDrawerOpen`)، وقائمة صفوف المعاينة (`_rows`). |
| `ProductCreateTopUtilityBar` | `StatelessWidget` | الشريط العلوي؛ يضم `_UtilityIconButton` (طي القائمة وتبديل الثيم)، عنوان النظام، `_ScopePillBadge`، `_LanguageSwitcherPill`، و`_UserAvatarChip`. |
| `ProductCreateNavigationSidebar` | `StatelessWidget` | القائمة الجانبية لقسم «النطاق التشغيلي الجاهز» عبر `_SidebarNavTile`. |
| `UnderlyingCatalogPreview` | `StatelessWidget` | واجهة الكتالوج الخلفية؛ تضم العنوان، زر `_PrimaryButton` («إضافة منتج جديد»)، وجدول المعاينة المكون من خلايا `_PreviewCell` وشارة قابلية البيع. |
| `CreateProductSlideOverDrawer` | `StatefulWidget` | الدرج الجانبي المنزلق لإدخال بيانات المنتج؛ يحتوي على رأس الدرج مع زر إغلاق، حقول `_DrawerInputField`، قائمتين منسدلتين لنوع الصنف ووحدة القياس، خيار `Checkbox` لقابلية البيع، شريط تنبيه/خطأ الضريبة، وتذييل يحتوي على `_SecondaryButton` و`_PrimaryButton`. |
| `_DrawerInputField` | `StatelessWidget` | حقل إدخال قياسي يدعم محاذاة الأرقام والرموز (`isLtrNumeric`) وحالة الخطأ (`hasError`). |
| `_PrimaryButton` / `_SecondaryButton` | `StatefulWidget` | أزرار الإجراءات الأساسية والثانوية بحالات التحويم والتركيز. |

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

1. **الشريط العلوي والقائمة الجانبية**:
   - **زر القائمة (`_UtilityIconButton`)**: يبدّل `_isSidebarOpen` لإظهار أو إخفاء القائمة الجانبية على الشاشات العريضة (`>= 1024px`).
   - **مبدّل اللغة (`_LanguageSwitcherPill`)**: يبدّل `_language` بين `ar` و`en` ويعيد توجيه `Directionality` وجميع التسميات وموضع الدرج الجانبي (`end: 0`) فوراً.
   - **مبدّل الثيم (`_UtilityIconButton`)**: يبدّل `_isDarkMode` بين `ProductCreatePalette.light` و`ProductCreatePalette.dark`.
   - **عناصر التنقل (`_SidebarNavTile`)**: يبرز العنصر النشط (`_activeNavId`) ويطلق رد النداء `onNavigate`.

2. **واجهة المعاينة الخلفية (`UnderlyingCatalogPreview`)**:
   - النقر على زر «إضافة منتج جديد» يعيد فتح الدرج (`_isDrawerOpen = true`) إذا كان مغلقاً.
   - الجدول يعرض الصفوف المحدثة لحظياً، ويلون شارة «قابل للبيع» بالأخضر (`palette.success`) عند `isSellable == true` وبالمحايد (`palette.subtle`) عند `false`.

3. **الدرج الجانبي والتحقق من النموذج (`CreateProductSlideOverDrawer`)**:
   - **التهيئة الأولية**: يعبّئ حقل الـ `SKU` بالقيمة `initialSku`، وحقل الضريبة بـ `initialTaxCode`، ويختار أول وحدة قياس متاحة (`PCS`).
   - **خيار «قابل للبيع» (`Checkbox`)**: عند تفعيله (`_isSellable == true`) يظهر شريط تنبيه يفيد بإلزامية إدخال رمز الضريبة؛ وعند إلغاء تفعيله يختفي التنبيه ويُصفّر خطأ التحقق (`_taxValidationError = false`).
   - **التحقق عند الحفظ (`_handleSubmit`)**:
     - إذا كان `_isSellable == true` وحقل الضريبة فارغاً، يتوقف الإرسال ويتحول `_taxValidationError` إلى `true` فتتلون حدود حقل الضريبة باللون الأحمر (`palette.onDanger`) ويتحول شريط التنبيه إلى حالة الخطأ (`palette.danger`).
     - عند الكتابة مجدداً في حقل الضريبة (`onChanged`)، يُمسح خطأ التحقق تلقائياً.
     - عند نجاح التحقق، يُمرّر نموذج `CreateProductFormModel` إلى `_handleSave` ليُدرج في أعلى `_rows`، ويُغلق الدرج تلقائياً، ويُستدعى `widget.onSaveProduct`.

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`ProductCreatePalette` — WCAG 2.2 AA)

تعتمد الشاشة أسطحاً مسطحة بحدود `1px` بدون تدرجات لونية زخرفية:

| الدور اللوني | الوضع الفاتح (`light`) | الوضع الداكن (`dark`) | الاستخدام |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة الرئيسية |
| `surface` | `#FFFFFF` | `#161B22` | الشريط العلوي، القائمة الجانبية، الجدول، الدرج، والحقول |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص والعناوين الرئيسية |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | التسميات الفرعية وتلميحات الإدخال |
| `subtle` | `#EEF2F6` | `#1F2630` | رأس الجدول، الصفوف المتناوبة (`0.5 alpha`)، وحالات التحويم |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والدرج والفواصل |
| `borderControl` | `#858E98` | `#6E7681` | حدود الأزرار والحقول |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | أزرار الإجراءات الأساسية ومؤشر الاختيار |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز بسمك `2px` |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | عنصر القائمة النشط وأفاتار المستخدم |
| `success` / `onSuccess` | `#DAFBE1` / `#116329` | `#12261E` / `#3FB950` | شارة «قابل للبيع: نعم» |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2D2206` / `#D29922` | تنبيه إلزامية رمز الضريبة قبل الخطأ |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | حالة خطأ حقل الضريبة وشريط التنبيه الأحمر |

### ب. الخطوط والمسافات والظلال (`ProductCreateTypography`, `ProductCreateSpacing`, `ProductCreateRadii`)

- **الخطوط**:
  - `IBM Plex Sans Arabic` للنصوص العامة (`display: 24px`, `heading: 18px`, `body: 14px`, `label: 13px`, `caption: 12px`).
  - `IBM Plex Mono` لأكواد `SKU` والضرائب (`numeric: 14px` مع `FontFeature.tabularFigures()` وفرض `TextDirection.ltr`).
- **المسافات والانحناءات**: سلم مسافات موحد (`4, 8, 12, 16, 24, 32`)، وانحناء `6px` للبطاقات وعناصر التحكم، و`9999px` للشارات الدائرية.
- **ظل الدرج الجانبي**: يستخدم `CreateProductSlideOverDrawer` ظلاً عمودياً خفيفاً (`blurRadius: 24`, `offset: (-4, 0)`, شفافية `0.14`) لإبراز طبقة الدرج فوق جدول الكتالوج.

### ج. الحالات البصرية والانتقالات (Visual States & Transitions)

- **التحويم (`Hover`)**: انتقال سلس بمدة `120ms` عبر `AnimatedContainer` في `_UtilityIconButton`، `_LanguagePillOption`، `_SidebarNavTile`، `_UserAvatarChip`، و`_SecondaryButton` نحو خلفية `palette.subtle`، بينما يستخدم `_PrimaryButton` تغيير الشفافية عبر `AnimatedOpacity` إلى `0.9` خلال `120ms`.
- **التركيز والخطأ (`Focus & Error`)**: يرتفع سمك الإطار إلى `2px` بلون `palette.focusRing` عند التركيز، ويتبدّل لون إطار `_DrawerInputField` إلى `palette.onDanger` في حالة الخطأ (`hasError == true`) مع تبدّل فوري للون شريط التنبيه أسفل الحقل من `warning` إلى `danger`.
