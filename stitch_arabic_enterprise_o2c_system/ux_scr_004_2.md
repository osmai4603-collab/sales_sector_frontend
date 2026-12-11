# التوثيق التقني: شاشة محاكي التسعير (`UX-SCR-004`)

- **اسم الشاشة البرمجي:** `PricingSimulatorScreen`
- **نموذج البيانات المحقون:** `PricingSimulatorData`
- **نظام التصميم المرجعي:** `Sales Backend O2C — Design System (WCAG 2.2 AA)`

---

## 1. هدف الشاشة (Screen Objective)

تُمثّل شاشة **محاكي التسعير (`UX-SCR-004`)** بيئة محاكاة تفاعلية لحظية (Interactive Pricing Sandbox) تتيح لمشغلي المبيعات اختبار سيناريوهات التسعير والخصومات والضرائب قبل إصدار عروض الأسعار أو أوامر البيع الرسمية.

تهدف الشاشة إلى تحقيق الوظائف التالية:

1. **إدارة سطور التسعير ديناميكياً:** السماح بإضافة سطور أصناف جديدة، وتعديل الكمية (`quantity`) وسعر الوحدة (`unitPrice`) وخصم السطر (`lineDiscount`) مباشرة داخل الجدول، وحذف أي سطر غير مطلوب.
2. **ضبط سياق التسعير العام:** اختيار العملة (`YER` أو `SAR`) وتحديد نسبة خصم المستند الإجمالي (`%`) مع حساب الأثر الضريبي والمالي فوراً.
3. **الحساب اللحظي والاعتماد الإداري:** إعادة حساب المجموع الفرعي، وخصومات السطور، وخصم المستند، والضريبة المعدلة، والإجمالي النهائي، مع إظهار تنبيه تحذيري تلقائي (`يتطلب اعتماد المدير للخصم`) عندما تتجاوز نسبة الخصم الفعلية عتبة الاعتماد (`approvalThresholdPercent = 5.0%`).
4. **إعادة التعيين والاحتساب الصريح:** توفير زر `إعادة ضبط` لاستعادة البيانات الأولية وزر `احتساب السعر` لتأكيد إعادة الاحتساب مع مؤشر تحميل.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على تخطيط متجاوب (`LayoutBuilder` بنقطة تحول `1024px`) يوزع الشاشة إلى منطقة تحرير السطور (`flex: 8`) وبطاقة الملخص المالي (`flex: 4`) على سطح المكتب، ويتحول إلى تكديس رأسي على الشاشات الأصغر.

### الشجرة البنائية العليا (Widget Hierarchy)

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── PricingTopUtilityBar (ارتفاع ثابت 56px)
        └── Expanded
            └── LayoutBuilder (isDesktop: maxWidth >= 1024)
                └── Row (crossAxisAlignment: CrossAxisAlignment.stretch)
                    ├── PricingNavigationSidebar (عرض ثابت 250px، يظهر عند isDesktop && _isSidebarOpen)
                    └── Expanded
                        └── SingleChildScrollView (padding: 24px)
                            └── Center
                                └── ConstrainedBox (maxWidth: 1440px)
                                    └── Column (crossAxisAlignment: CrossAxisAlignment.stretch)
                                        ├── PricingPageHeader (Wrap: العنوان + زر إعادة الضبط)
                                        ├── SizedBox (height: 16px)
                                        └── _buildMainGrid
                                            ├── على سطح المكتب (Row):
                                            │   ├── Expanded (flex: 8) -> leftRegion:
                                            │   │   ├── PricingContextBar (العملة + خصم المستند)
                                            │   │   ├── SizedBox (height: 16px)
                                            │   │   ├── PricingLinesTable (جدول السطور القابل للتمرير أفقياً)
                                            │   │   ├── SizedBox (height: 12px)
                                            │   │   └── PricingActionBar (إضافة سطر + احتساب السعر)
                                            │   ├── SizedBox (width: 16px)
                                            │   └── Expanded (flex: 4) -> PricingSummaryCard
                                            └── على الشاشات الأصغر (Column):
                                                ├── leftRegion
                                                ├── SizedBox (height: 16px)
                                                └── PricingSummaryCard
```

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة والحسابية (Injected & Computed Models)

- `PricingScopeModel`: بيانات المستأجر والشركة والمستخدم الحالي.
- `PricingNavItemModel`: عناصر القائمة الجانبية للوحدات الجاهزة والمقفلة.
- `CurrencyOptionModel`: خيارات العملات المتاحة (`code`, `labelAr`, `labelEn`).
- `PricingLineItemModel`: يمثل سطراً واحداً مع خصائص محسوبة (`netAmount`, `taxAmount`, `lineTotal`) ودالة `copyWith` لتحديث الحقول دون طفرة مباشرة.
- `PricingSummaryModel`: نموذج محسوب عبر `PricingSummaryModel.compute(...)` يستنتج `subtotal`, `lineDiscounts`, `documentDiscount`, `totalTax`, `grandTotal`, و`requiresManagerApproval`.
- `PricingSimulatorData`: النموذج الجذري المحقون في `PricingSimulatorScreen`.

### ب. المكونات المرئية (UI Widgets)

1. **الشريط العلوي (`PricingTopUtilityBar`):**
   - `_UtilityIconButton` (طي القائمة وتبديل الثيم)، `_ScopePillBadge`، `_LanguageSwitcherPill` (`_LanguagePillOption`)، و`_UserAvatarChip`.
2. **القائمة الجانبية (`PricingNavigationSidebar`):**
   - 3 عناصر `_SidebarNavTile` نشطة + فاصل `Divider` + 7 عناصر `_SidebarNavTile` مقفلة.
3. **رأس الصفحة (`PricingPageHeader`):**
   - عنوان `محاكي التسعير` + زر `_SecondaryButton` (`إعادة ضبط`).
4. **شريط سياق التسعير (`PricingContextBar`):**
   - قائمة منسدلة للعملة (`DropdownButton<String>`) بعرض `210px`.
   - حقل إدخال رقمي لخصم المستند (`TextField` باتجاه `LTR`) بعرض `190px`.
5. **جدول سطور التسعير (`PricingLinesTable`):**
   - صف الرأس مكوّن من 7 خلايا `_HeaderCell` (`الصنف` `210px`، `الكمية` `88px`، `سعر الوحدة` `120px`، `خصم السطر` `110px`، `الضريبة` `100px`، `إجمالي السطر` `115px`، وعمود الحذف `52px`).
   - صفوف `_PricingLineRow` (تحمل `ValueKey(line.id)`) وتحتوي على 3 حقول `_InlineNumericField`، وخلية ضريبة وإجمالي محسوبتين، وزر `_DeleteLineButton`.
6. **شريط الإجراءات (`PricingActionBar`):**
   - زر `_SecondaryButton` (`إضافة سطر`) وزر `_PrimaryCalculateButton` (`احتساب السعر`).
7. **بطاقة ملخص التسعير (`PricingSummaryCard`):**
   - العنوان `ملخص التسعير`.
   - شارة تحذير شرطية (`يتطلب اعتماد المدير للخصم`) بلون `palette.warning`.
   - 4 صفوف `_SummaryBreakdownRow` (`المجموع الفرعي`، `خصم السطور`، `خصم المستند`، `إجمالي الضريبة`).
   - فاصل `Divider` ثم صف الإجمالي النهائي باستخدام `RichText` لفصل القيمة الرقمية عن رمز العملة.

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تُدار الحالة في `_PricingSimulatorScreenState` مع إعادة حساب `_summary` تلقائياً عند أي تغيير:

| الأداة / المكون | الحالات المدعومة (States) | السلوك والتغيّر عند التفاعل |
| :--- | :--- | :--- |
| **`_UtilityIconButton` و`_SecondaryButton`** | `default`, `hovered`, `focused` | عند التمرير تتغير الخلفية إلى `subtle`؛ وعند التركيز عبر لوحة المفاتيح يزداد سمك الحدود إلى `2px` بلون `focusRing`. |
| **قائمة العملة (`DropdownButton`)** | `YER`, `SAR` | تغيير العملة يحدّث `_currencyCode` ويعكس الرمز فوراً في جميع صفوف `PricingSummaryCard` والإجمالي النهائي. |
| **حقل خصم المستند (`TextField`)** | `enabled`, `focused`, `clamped` | يقبل أرقاماً عشرية باتجاه `LTR`، ويقيّد القيمة بين `0.0` و`100.0` عبر `clamp(0.0, 100.0)` ثم يعيد حساب `_summary` لحظياً. |
| **`_PricingLineRow` و`_InlineNumericField`** | `striped`, `editing`, `focused`, `synced` | يحتفظ كل صف بثلاثة `TextEditingController` مستقلة، ويستخدم `didUpdateWidget` لمزامنة النصوص عند إعادة الضبط. تعديل الكمية أو السعر أو الخصم يحدّث السطر (`copyWith`) ويعيد حساب الضريبة وإجمالي السطر وملخص التسعير فوراً. |
| **`_DeleteLineButton`** | `default`, `hovered`, `focused` | عند التمرير تتحول الخلفية إلى `danger` والأيقونة إلى `onDanger` لتنبيه المستخدم لطبيعة الإجراء الحذفية. النقر يحذف السطر ويعيد حساب الملخص؛ وإذا فرغ الجدول تظهر رسالة توجيهية لإضافة سطر. |
| **زر `إضافة سطر` وزر `إعادة ضبط`** | `default`, `hovered`, `focused` | `إضافة سطر` يضيف صنفاً افتراضياً جديداً بمعرّف فريد؛ `إعادة ضبط` يعيد العملة وخصم المستند والسطور إلى قيمها الأولية. |
| **`_PrimaryCalculateButton`** | `default`, `hovered`, `pressed`, `focused`, `loading` | في الحالة العادية تتغير الشفافية (`0.90` عند التمرير، `0.85` عند الضغط). عند النقر يدخل حالة `_isCalculating = true` لمدة `350ms`، فيتحول المؤشر إلى `progress`، وتنخفض الشفافية إلى `0.75`، ويظهر `CircularProgressIndicator` (`16x16`) بدلاً من الأيقونة مع تعطيل النقر المتكرر. |
| **شارة الاعتماد في `PricingSummaryCard`** | `hidden`, `visible` | تظهر الشارة التحذيرية فقط عندما تكون نسبة الخصم الفعلي `>= approvalThresholdPercent` (`5.0%`) وتختفي تلقائياً عند انخفاضها. |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان (`PricingPalette` — Flat & WCAG 2.2 AA)

تعتمد الشاشة أسطحاً مسطحة تماماً (`Zero Gradients` و`Zero Drop Shadows`) مع حدود `1px`:

| الرمز (Token) | الوضع الفاتح (Light) | الوضع الداكن (Dark) | الاستخدام الرئيسي |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة العامة |
| `surface` | `#FFFFFF` | `#161B22` | البطاقات، الجدول، الحقول، الشريط العلوي |
| `subtle` | `#EEF2F6` | `#1F2630` | رأس الجدول، الصفوف الفردية (`0.4` شفافية)، التمرير |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص والأرقام الأساسية |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | التسميات الفرعية، الضريبة، رموز العملات |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والجدول والفواصل |
| `borderControl` | `#858E98` | `#6E7681` | حدود الأزرار والحقول والقوائم |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | زر `احتساب السعر` |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز (`2px`) |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | العنصر النشط في القائمة وأفاتار المستخدم |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2D2206` / `#D29922` | شارة تنبيه اعتماد المدير للخصم |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | حالة التمرير على زر حذف السطر |

### ب. الخطوط والطباعة (`PricingTypography`)

- **النصوص العربية والإنجليزية:** `IBM Plex Sans Arabic` (`display: 24px w600`، `heading: 18px w600`، `body: 14px w400`، `label: 13px w500`، `caption: 12px w400`).
- **الأرقام والمبالغ (`formatDecimal3`):** `IBM Plex Mono` (`14px w500/w600` و`18px w600` للإجمالي النهائي) مع `FontFeature.tabularFigures()` واتجاه `LTR` صريح وفواصل آلاف مع 3 خانات عشرية.

### ج. المسافات والانحناءات (`PricingSpacing` & `PricingRadii`)

- **المسافات:** `xs = 4px`، `sm = 8px`، `md = 12px`، `lg = 16px`، `xl = 24px`، `xxl = 32px`.
- **الاستدارة:** `control = 6px`، `card = 6px`، `pill = 9999px` (لشارات النطاق والاعتماد ومبدّل اللغة).

### د. التأثيرات الانتقالية (Animations & State Transitions)

1. **انتقالات الخلفية والحدود (`AnimatedContainer` — `120ms`):**
   - مطبّقة في `_UtilityIconButton`، `_LanguagePillOption`، `_UserAvatarChip`، `_SidebarNavTile`، `_DeleteLineButton`، و`_SecondaryButton` لإعطاء استجابة بصرية فورية عند التمرير أو التركيز.
2. **انتقالات الشفافية (`AnimatedOpacity` — `120ms`):**
   - مطبّقة في `_PrimaryCalculateButton` للانتقال بين `1.0` (عادي)، `0.90` (تمرير)، `0.85` (ضغط)، و`0.75` (جاري الاحتساب).
3. **حالة الاحتساب غير المتزامنة:**
   - تبديل لحظي بين أيقونة الآلة الحاسبة ومؤشر `CircularProgressIndicator` لمدة `350ms`.
