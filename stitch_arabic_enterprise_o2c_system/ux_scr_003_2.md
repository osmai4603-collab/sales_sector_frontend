# التوثيق التقني: شاشة كتالوج المنتجات (`UX-SCR-003`)

- **اسم الشاشة البرمجي:** `ProductCatalogScreen`
- **نموذج البيانات المحقون:** `ProductCatalogData`
- **نظام التصميم المرجعي:** `Sales Backend O2C — Design System (WCAG 2.2 AA)`

---

## 1. هدف الشاشة (Screen Objective)

تُمثّل شاشة **كتالوج المنتجات (`UX-SCR-003`)** مركز استعراض وتفتيش الأصناف التجارية والخدمية داخل نظام المبيعات والتدفق النقدي (Order-to-Cash).

تهدف الشاشة إلى تحقيق الوظائف التالية:

1. **تصفح والبحث الفوري في الأصناف:** تمكين المستخدم من البحث الفوري برمز المنتج (`SKU`) أو الاسم العربي أو الاسم الإنجليزي، وتصفية النتائج حسب نوع الصنف (`الكل`، `منتج مخزني`، `خدمة`).
2. **التحكم في كثافة عرض البيانات:** إتاحة التبديل بين الكثافة المضغوطة (`Compact — 36px`) والكثافة القياسية (`Standard — 48px`) لتناسب تفضيل المشغل وحجم البيانات.
3. **عرض التفاصيل المرجعية والضريبية في لوحة جانبية متزامنة:** عند اختيار أي صف في الجدول، تُعرض تفاصيله الكاملة في `ProductDetailSidePanel` شاملةً المعرف الفريد (`ItemRef`)، ووحدة القياس الأساسية (`Base UOM`)، ورمز الضريبة وحالتها، مع زر مباشر لفتح الصنف في **محاكي التسعير**.
4. **إدارة الفجوة التشغيلية (`GAP-002`):** توضيح حالة تعطيل زر `إضافة منتج` بشارة معلوماتية (`إنشاء الأصناف بانتظار مرجع وحدات القياس — GAP-002`) لمنع إنشاء أصناف ناقصة البيانات المرجعية.
5. **معالجة حالات عدم التطابق وإعادة الضبط:** توفير بطاقة واضحة لحالة عدم وجود نتائج مطابقة (`CatalogEmptyFilterCard`) مع زر لإعادة ضبط جميع الفلاتر بضغطة واحدة.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على تخطيط سطحي متجاوب (`LayoutBuilder` بنقطة تحول `1024px` لسطح المكتب)، محاط بـ `Directionality` لضبط الاتجاه (`RTL` للعربية و`LTR` للإنجليزية) و`Scaffold` بخلفية `palette.canvas`.

### الشجرة البنائية العليا (Widget Hierarchy)

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── CatalogTopUtilityBar (ارتفاع ثابت 56px)
        └── Expanded
            └── LayoutBuilder (isDesktop: maxWidth >= 1024)
                └── Row (crossAxisAlignment: CrossAxisAlignment.stretch)
                    ├── CatalogNavigationSidebar (عرض ثابت 250px، يظهر عند isDesktop && _isSidebarOpen)
                    └── Expanded (منطقة العمل الرئيسية)
                        └── SingleChildScrollView (padding: 24px)
                            └── Center
                                └── ConstrainedBox (maxWidth: 1440px)
                                    └── Column (crossAxisAlignment: CrossAxisAlignment.stretch)
                                        ├── CatalogPageHeader (Wrap: العنوان + شارة GAP-002 + زر إضافة منتج المعطل)
                                        ├── SizedBox (height: 16px)
                                        ├── CatalogFilterToolbar (بطاقة البحث + نوع الصنف + كثافة العرض)
                                        ├── SizedBox (height: 16px)
                                        └── _buildWorkspaceGrid
                                            ├── على سطح المكتب (Row):
                                            │   ├── Expanded (flex: 8) -> جدول البيانات + بطاقة إعادة الضبط
                                            │   ├── SizedBox (width: 16px)
                                            │   └── Expanded (flex: 4) -> ProductDetailSidePanel
                                            └── على الشاشات الأصغر (Column):
                                                ├── جدول البيانات + بطاقة إعادة الضبط
                                                ├── SizedBox (height: 16px)
                                                └── ProductDetailSidePanel
```

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Injected Data Models)

- `CatalogScopeModel`: بيانات المستأجر (`tenantId`) والشركة (`companyId`) والمستخدم الحالي.
- `CatalogNavItemModel`: عناصر القائمة الجانبية للوحدات الجاهزة والمقفلة.
- `ProductCatalogItemModel`: نموذج الصنف الكامل (`itemRef`, `sku`, `nameAr`, `nameEn`, `itemType`, `baseUomId`, `taxCode`, `taxStatusAr`, `taxStatusEn`, `isSellable`).
- `ProductCatalogData`: النموذج الجذري المحقون في `ProductCatalogScreen` ويضم بيانات النطاق، وعناصر التنقل، وبيانات إشعار `GAP-002`، وقائمة الأصناف.

### ب. المكونات المرئية (UI Widgets)

1. **الشريط العلوي (`CatalogTopUtilityBar`):**
   - `_ControlIconButton` لطي/توسيع القائمة الجانبية.
   - عنوان النظام + `_ScopePillBadge`.
   - `_LanguageSwitcherPill` (يستخدم `_SegmentedPillOption` بنمط كبسولة `isPill: true`).
   - `_ControlIconButton` لتبديل المظهر الفاتح/الداكن.
   - `_UserAvatarChip` لعرض أفاتار المستخدم واسمه.
2. **القائمة الجانبية (`CatalogNavigationSidebar`):**
   - 3 عناصر `_SidebarNavTile` في القسم التشغيلي الجاهز.
   - فاصل `Divider` ثم عنوان القسم المقفل مع أيقونة `Icons.lock_outline` و7 عناصر `_SidebarNavTile` مقفلة.
3. **رأس الصفحة (`CatalogPageHeader`):**
   - العنوان `كتالوج المنتجات`.
   - شارة الفجوة المعلوماتية `GAP-002` بلون `palette.info`.
   - زر `إضافة منتج` المعطل بصرياً وسلوكياً.
4. **شريط أدوات التصفية (`CatalogFilterToolbar`):**
   - حقل البحث النصي `TextField` بعرض `340px` مع أيقونة بحث وأيقونة مسح (`Icons.close`) تظهر عند وجود نص.
   - قائمة منسدلة `DropdownButton<ProductItemType>` بعرض `190px` لاختيار نوع الصنف.
   - مبدّل كثافة العرض المكوّن من عنصري `_SegmentedPillOption` بنمط مستطيل (`isPill: false`: `مضغوط` / `قياسي`).
5. **جدول البيانات (`CatalogDataTable`):**
   - صف الرأس مكوّن من 5 خلايا `_HeaderCell` (`رمز المنتج (SKU)` `120px`، `اسم المنتج` `240px`، `نوع الصنف` `130px`، `رمز الضريبة` `120px`، `قابل للبيع` `110px`).
   - صفوف البيانات `_CatalogTableRow`، وكل صف مقسم إلى 5 خلايا `_DataCell` مع شارة `SellableStatusBadge` في العمود الأخير.
6. **بطاقة حالة عدم التطابق (`CatalogEmptyFilterCard`):**
   - أيقونة `Icons.search_off_outlined` + نص الحالة + زر `_SecondaryActionButton` (`إعادة ضبط الفلاتر`).
7. **اللوحة الجانبية للتفاصيل (`ProductDetailSidePanel`):**
   - رأس يعرض الاسم و`SKU`.
   - صندوق `SelectableText` لعرض `ItemRef` بنص قابل للنسخ.
   - 3 صفوف `_DetailMetadataRow` (`وحدة القياس الأساسية`, `رمز الضريبة`, `الحالة الضريبية`).
   - زر `_PrimaryActionButton` (`فتح في محاكي التسعير`).

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تُدار حالة الشاشة داخل `_ProductCatalogScreenState`، وتستجيب الأدوات وفق الآتي:

| الأداة / المكون | الحالات المدعومة (States) | السلوك والتغيّر عند التفاعل |
| :--- | :--- | :--- |
| **`_ControlIconButton` و`_SecondaryActionButton`** | `default`, `hovered`, `focused` | يستخدمان `FocusableActionDetector` لرصد التمرير والتركيز؛ عند التمرير تتغير الخلفية إلى `subtle`، وعند التركيز يزداد سمك الحدود إلى `2px` بلون `focusRing`. |
| **حقل البحث (`TextField` في `CatalogFilterToolbar`)** | `empty`, `typing`, `focused` | يحدّث `_searchQuery` فورياً عبر `onChanged` لتصفية الجدول بالـ `SKU` أو الاسم العربي أو الإنجليزي. عند امتلاء النص يظهر زر `Icons.close` لمسح البحث وإعادة القائمة. |
| **قائمة نوع الصنف (`DropdownButton`)** | `all`, `goods`, `service` | تغيّر `_selectedType` وتعيد حساب `_filteredItems` فوراً. |
| **مبدّل الكثافة (`_SegmentedPillOption`)** | `compact (36px)`, `standard (48px)` | يغيّر `_density` مما يعدل `minHeight` لكل صف في `CatalogDataTable` فوراً. |
| **زر `إضافة منتج` في `CatalogPageHeader`** | `disabled (GAP-002)` | مؤشر `SystemMouseCursors.forbidden`، خلفية `subtle`، حدود `borderDefault`، ونص ثانوي `onSurfaceSecondary` دون استجابة للنقر. |
| **`_CatalogTableRow`** | `default`, `striped`, `hovered`, `selected` | - **المحدد (`selected`):** خلفية `info` بشفافية `0.6`.<br>- **التمرير (`hovered`):** خلفية `subtle`.<br>- **المتناوب (`striped`):** خلفية `subtle` بشفافية `0.5`.<br>النقر يحدّث `_selectedItemRef` ويعكس بيانات الصف فوراً في `ProductDetailSidePanel`. |
| **`SellableStatusBadge`** | `sellable (true)`, `notSellable (false)` | - **`true`:** خلفية `success`، أيقونة `check_circle_outline`، ونص `نعم` بلون `onSuccess` بدون حدود.<br>- **`false`:** خلفية `subtle`، حدود `borderDefault`، أيقونة `remove_circle_outline`، ونص `لا` بلون `onSubtle`. |
| **`CatalogEmptyFilterCard`** | `previewMode`, `activeEmpty` | عند وجود نتائج يظهر بعنوان تمهيدي (`نموذج حالة عدم تطابق التصفية`)؛ وعند خلو `_filteredItems` يختفي الجدول وتبقى البطاقة كحالة فارغة نشطة. النقر على `إعادة ضبط الفلاتر` يصفر البحث والنوع ويعيد تحديد أول صنف. |
| **`ProductDetailSidePanel` و`_PrimaryActionButton`** | `empty`, `populated`, `hovered`, `pressed`, `focused`, `disabled` | إذا لم يوجد صنف محدد يعرض رسالة `لم يتم تحديد صنف` ويعطّل الزر (شفافية `0.55` ومؤشر `forbidden`). عند التوفر يدعم الزر شفافية `0.90` عند التمرير و`0.85` عند الضغط (`onTapDown`) وحدود تركيز `2px` (`focusRing`). |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان (`CatalogPalette` — Flat & WCAG 2.2 AA)

تلتزم الشاشة بأسطح مسطحة (`Zero Gradients` و`Zero Shadows`) وحدود `1px`:

| الرمز (Token) | الوضع الفاتح (Light) | الوضع الداكن (Dark) | الاستخدام الرئيسي |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة العامة |
| `surface` | `#FFFFFF` | `#161B22` | البطاقات، الجدول، الشريط العلوي، اللوحة الجانبية |
| `subtle` / `onSubtle` | `#EEF2F6` / `#1F2328` | `#1F2630` / `#F0F6FC` | رأس الجدول، الصفوف المتناوبة، شارة غير قابل للبيع |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص الأساسية والعناوين |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | التسميات الفرعية والعناصر المقفلة |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والجدول |
| `borderControl` | `#858E98` | `#6E7681` | حدود الحقول والأزرار والقوائم |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | زر فتح محاكي التسعير |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز (`2px`) |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | شارة `GAP-002`، العنصر النشط، الصف المحدد |
| `success` / `onSuccess` | `#DAFBE1` / `#116329` | `#12261E` / `#3FB950` | شارة `قابل للبيع: نعم` |

### ب. الخطوط والطباعة (`CatalogTypography`)

- **النصوص العربية والإنجليزية:** `IBM Plex Sans Arabic` (`display: 24px w600`، `heading: 18px w600`، `body: 14px w400`، `label: 13px w500`، `caption: 12px w400`).
- **الأرقام والمعرّفات (`SKU`, `ItemRef`, `Base UOM`, `Tax Code`):** `IBM Plex Mono` (`14px w500` أو `12px w400`) مع `FontFeature.tabularFigures()` واتجاه `LTR` صريح داخل الخلايا وصندوق `SelectableText`.

### ج. المسافات والانحناءات (`CatalogSpacing` & `CatalogRadii`)

- **المسافات:** `xs = 4px`، `sm = 8px`، `md = 12px`، `lg = 16px`، `xl = 24px`، `xxl = 32px`.
- **الاستدارة:** `control = 6px`، `card = 6px`، `pill = 9999px` (لشارات الحالة ومبدّل اللغة).

### د. التأثيرات الانتقالية (Animations & State Transitions)

1. **انتقالات التمرير والتحديد (`AnimatedContainer` — `120ms`):**
   - مستخدمة في `_ControlIconButton`، `_SegmentedPillOption`، `_UserAvatarChip`، `_SidebarNavTile`، `_CatalogTableRow`، و`_SecondaryActionButton` لتبديل الخلفية والحدود بسلاسة عند التمرير أو التركيز أو التحديد.
2. **انتقالات الشفافية التفاعلية (`AnimatedOpacity` — `120ms`):**
   - مستخدمة في `_PrimaryActionButton` للانتقال بين `1.0` (عادي)، `0.90` (تمرير)، `0.85` (ضغط)، و`0.55` (معطل).
3. **التحول المتجاوب لتخطيط الشبكة (`LayoutBuilder`):**
   - انتقال فوري بين عرض العمودين (`8:4` على `>= 1024px`) والعرض الرأسي المتكدس على الشاشات الأصغر مع إخفاء القائمة الجانبية تلقائياً دون `1024px`.
