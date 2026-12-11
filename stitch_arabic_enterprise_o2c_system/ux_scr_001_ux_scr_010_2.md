# التوثيق التقني: شاشة تقارير العمليات وأعمار الديون — ملخص المبيعات (`UX-SCR-001 + UX-SCR-010`)

- **اسم الشاشة البرمجي:** `ReportsSalesSummaryScreen`
- **نموذج البيانات المحقون:** `SalesSummaryReportData`
- **نظام التصميم المرجعي:** `Sales Backend O2C — Design System (WCAG 2.2 AA)`

---

## 1. هدف الشاشة (Screen Objective)

تُمثّل هذه الشاشة نقطة الدخول التشغيلية الرئيسية (Operational Landing & Reporting Hub) لمديري المبيعات والعمليات داخل نظام المبيعات والتدفق النقدي (Order-to-Cash).

تهدف الشاشة إلى تحقيق الوظائف التالية:

1. **توفير نظرة تنفيذية شاملة على الأداء التجاري:** عرض مؤشرات الأداء الرئيسية (KPIs) لإجمالي المبيعات، وعدد الأوامر المؤكدة، وإجمالي الفواتير، وإجمالي التحصيلات خلال فترة زمنية محددة.
2. **تمكين التصفية الزمنية الدقيقة والتحقق من صلاحيتها:** السماح للمستخدم بتحديد نطاق تاريخ (`من تاريخ` إلى `إلى تاريخ` بصيغة `YYYY-MM-DD`) لتصفية جدول التفصيل اليومي، مع منع الاستعلام غير الصالح عند تقدم تاريخ البداية على تاريخ النهاية.
3. **الالتزام بالشفافية التشغيلية (NFR-005):** تنبيه المستخدم بوضوح عبر شريط معلومات ثابت إلى أن الأرقام تعتمد على إسقاطات شبه آنية (Near-real-time projections) مع توفير زر **تحديث يدوي** لإعادة جلب البيانات عند الحاجة.
4. **عزل النطاق والتوطين الفوري:** إظهار هوية المستأجر (`tenantId`) والشركة (`companyId`) بوضوح في الشريط العلوي، ودعم التبديل الفوري بين اللغة العربية (`RTL`) والإنجليزية (`LTR`) وبين المظهر الفاتح (`Light`) والداكن (`Dark`).
5. **توضيح النطاق التشغيلي المتاح مقابل الوحدات قيد التجهيز:** فصل وحدات النطاق الجاهز (التقارير، كتالوج المنتجات، محاكي التسعير) عن الوحدات المقفلة مؤقتاً في القائمة الجانبية.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على هيكل تخطيط سطحي (Flat Enterprise Shell) متجاوب لسطح المكتب والويب، يحيط به `Directionality` لضبط اتجاه الواجهة (`TextDirection.rtl` للعربية و`TextDirection.ltr` للإنجليزية) ثم `Scaffold` بخلفية `palette.canvas`.

### الشجرة البنائية العليا (Widget Hierarchy)

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── AppTopUtilityBar (ارتفاع ثابت 56px، عرض كامل)
        └── Expanded
            └── Row (crossAxisAlignment: CrossAxisAlignment.stretch)
                ├── AnimatedContainer (القائمة الجانبية: عرض 250px عند التوسيع، 0px عند الطي)
                │   └── AppNavigationSidebar (SingleChildScrollView -> Column)
                └── Expanded (منطقة المحتوى الرئيسية)
                    └── SingleChildScrollView (padding: 24px)
                        └── Center
                            └── ConstrainedBox (maxWidth: 1440px)
                                └── Column (crossAxisAlignment: CrossAxisAlignment.stretch)
                                    ├── _PageHeader (Wrap: العنوان الرئيسي + زر التحديث اليدوي)
                                    ├── SizedBox (height: 16px)
                                    ├── NfrFreshnessInfoBanner (شريط تنبيه حداثة البيانات)
                                    ├── SizedBox (height: 16px)
                                    ├── ReportTabsBar (شريط التبويبات الثلاث)
                                    ├── SizedBox (height: 16px)
                                    ├── DateRangeFilterBar (بطاقة حقول التصفية الزمنية + رسالة الخطأ)
                                    ├── SizedBox (height: 16px)
                                    ├── _KpiGridSection (LayoutBuilder + Wrap متجاوب: 4 / 2 / 1 أعمدة)
                                    ├── SizedBox (height: 16px)
                                    └── DailySalesBreakdownSection (رأس الجدول + المنطقة الزمنية + Table أفقي التمرير)
```

---

## 3. المكونات الداخلية (Component Breakdown)

تم تقسيم الشاشة إلى نماذج بيانات مستقلة ومجموعة من الـ Widgets المعيارية القابلة لإعادة الاستخدام:

### أ. نماذج البيانات المحقونة (Injected Data Models)

- `AppScopeModel`: يحمل بيانات النطاق (`tenantId`, `companyId`, `userNameAr`, `userNameEn`, `userInitial`).
- `NavItemModel`: يمثل عنصر تنقل في القائمة الجانبية (`id`, `labelAr`, `labelEn`, `icon`, `isLocked`).
- `KpiMetricModel`: يمثل بطاقة مؤشر أداء (`id`, `labelAr`, `labelEn`, `formattedValue`, `currencyCode`, `icon`).
- `DailySalesRowModel`: يمثل صفاً واحداً في جدول التفصيل اليومي (`date`, `confirmedOrders`, `currency`, `totalSales`, `totalInvoices`, `totalCollections`).
- `SalesSummaryReportData`: النموذج الجذري المحقون في `ReportsSalesSummaryScreen` ويجمع كافة القوائم والتواريخ الافتراضية (`initialFromDate`, `initialToDate`).

### ب. المكونات المرئية (UI Widgets)

1. **الشريط العلوي (`AppTopUtilityBar`):**
   - `_OutlinedControlIconButton` (زر طي/توسيع القائمة الجانبية).
   - عنوان النظام النصي (`نظام المبيعات والتدفق النقدي`).
   - `_ScopePillBadge` (شارة كبسولية تعرض `المستأجر` و`الشركة` بأرقام LTR).
   - `_LanguageSwitcherPill` وبداخلها `_LanguageChip` (خيارا `العربية` و`English`).
   - `_OutlinedControlIconButton` (زر تبديل المظهر الفاتح/الداكن).
   - `_UserAvatarButton` (شعار الحرف الأول للمستخدم + المسمى الوظيفي + أيقونة القائمة).
2. **القائمة الجانبية (`AppNavigationSidebar`):**
   - عنوان القسم الجاهز (`النطاق التشغيلي الجاهز`) + 3 عناصر `_SidebarNavItem` نشطة.
   - فاصل أفقي `Divider`.
   - عنوان القسم المقفل (`العمليات التجارية (قيد التجهيز)`) مع أيقونة القفل `Icons.lock_outline` + 7 عناصر `_SidebarNavItem` مقفلة.
3. **رأس الصفحة (`_PageHeader`):**
   - نص العنوان الرئيسي (`تقارير العمليات وأعمار الديون`).
   - `ManualRefreshButton` (زر التحديث اليدوي).
4. **شريط حداثة البيانات (`NfrFreshnessInfoBanner`):**
   - حاوية تنبيه معلوماتية تحتوي على أيقونة `Icons.info_outline` ونص التوضيح الخاص بالإسقاطات شبه الآنية.
5. **شريط تبويبات التقارير (`ReportTabsBar`):**
   - 3 عناصر `_ReportTabButton` (`ملخص المبيعات`, `متأخرات التسليم`, `أعمار الديون التجارية`).
6. **شريط التصفية بالتاريخ (`DateRangeFilterBar`):**
   - حقلان من نوع `_LtrDateField` (`من تاريخ`, `إلى تاريخ`).
   - زر `_PrimaryCtaButton` (`تطبيق التصفية`).
   - حاوية رسالة خطأ التحقق الشرطية (`validationError != null`).
7. **شبكة مؤشرات الأداء (`_KpiGridSection`):**
   - `LayoutBuilder` يوزع 4 بطاقات `KpiSummaryCard` عبر `Wrap` (4 أعمدة على العرض `>= 960px`، عمودان على `>= 600px`، عمود واحد دون ذلك).
8. **قسم التفصيل اليومي (`DailySalesBreakdownSection`):**
   - صف علوي يعرض العنوان (`التفصيل اليومي للفترة`) ومعلومة التوقيت (`Asia/Aden (UTC+03:00)`).
   - جدول `Table` داخل `SingleChildScrollView` أفقي بحد أدنى للعرض `920px` ومكوّن من 6 أعمدة، باستخدام `_HeaderCell` لصف الرأس و`_NumericCell` لخلايا البيانات.

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تُدار حالة الشاشة داخل `_ReportsSalesSummaryScreenState`، وتستجيب كل أداة لمدخلات المستخدم على النحو التالي:

| الأداة / المكون | الحالات المدعومة (States) | السلوك والتغيّر عند التفاعل |
| :--- | :--- | :--- |
| **`_OutlinedControlIconButton`** (زر القائمة / زر الثيم) | `default`, `hovered` | عند مرور المؤشر (`MouseRegion`) يتغير لون الخلفية من `surface` إلى `subtle` ويتغير المؤشر إلى `click`. عند النقر يتم تبديل `_isSidebarExpanded` أو `_isDarkMode`. |
| **`_LanguageSwitcherPill` / `_LanguageChip`** | `selected`, `unselected` | العنصر المحدد يأخذ خلفية `surface` وحدود `borderDefault` ونصاً بلون `onSurface`؛ غير المحدد يبقى شفافاً بنص `onSurfaceSecondary`. النقر يعيد بناء الشاشة باللغة والاتجاه (`RTL`/`LTR`) المقابلين. |
| **`AppNavigationSidebar` & `_SidebarNavItem`** | `active`, `hovered`, `default`, `locked` | - **النشط (`active`):** خلفية `info`، حدود `onInfo` بنسبة 20%، نص وأيقونة بلون `onInfo`.<br>- **التمرير (`hovered`):** خلفية `subtle` للعناصر الجاهزة فقط.<br>- **المقفل (`isLocked`):** مؤشر `forbidden`، ارتفاع مضغوط `32px`، نص ثانوي، ولا يستجيب للنقر (`onTap: null`).<br>- **طي القائمة:** يتقلص عرض الحاوية إلى `0` مع إخفاء المحتوى عبر `Clip.hardEdge`. |
| **`ManualRefreshButton`** | `idle`, `hovered`, `refreshing` | في حالة `idle` يعرض أيقونة التحديث ونص `تحديث يدوي` مع تغيير الخلفية إلى `subtle` عند التمرير. عند النقر يدخل حالة `_isRefreshing = true` لمدة `650ms`، فيتحول المؤشر إلى `wait`، ويُعطّل النقر، وتظهر أداة `CircularProgressIndicator` (`16x16`) مع نص `جاري التحديث...`. |
| **`ReportTabsBar` & `_ReportTabButton`** | `selected`, `unselected` | التبويب النشط يظهر بخط سفلي `2px` بلون `primary` ونص `primary`؛ التبويبات غير النشطة بخط سفلي شفاف ونص `onSurfaceSecondary`. النقر يحدّث `_activeTab`. |
| **`_LtrDateField`** | `enabled`, `focused` | يجبر اتجاه الإدخال على `LTR` حتى في الواجهة العربية لضمان كتابة التاريخ بصيغة `YYYY-MM-DD` بشكل سليم. في حالة التركيز (`focused`) يزداد سمك الحدود من `1px` (`borderControl`) إلى `2px` (`focusRing`). |
| **`_PrimaryCtaButton`** | `default`, `hovered` | خلفية وحدود بلون `primary` ونص `onPrimary`. عند التمرير تنخفض الشفافية إلى `0.9`. عند النقر يستدعي `_applyDateFilter()`. |
| **`DateRangeFilterBar` (منطق التحقق)** | `valid`, `invalid` | يتحقق من عدم خلو الحقلين وأن `from <= to`. في حال الخطأ، يظهر شريط تحذيري بخلفية `danger` ونص `onDanger` دون تعديل صفوف الجدول. في حال الصحة، يختفي التنبيه وتُصفّى `_filteredRows` حسب النطاق الزمني. |
| **`KpiSummaryCard`** | `default`, `hovered` | بطاقة بحدود `borderDefault`؛ عند تمرير المؤشر تتحول الحدود إلى `borderControl` لتعزيز التمييز البصري. |
| **`DailySalesBreakdownSection` (`Table`)** | `zebra-striping`, `horizontal-scroll` | الصفوف الفردية تأخذ خلفية `subtle` بشفافية `0.5` والزوجية تأخذ `surface`. عند ضيق الشاشة عن `920px` يتفعل التمرير الأفقي السلس للحفاظ على قراءة الأرقام دون التفاف مخل. |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان (Color Palette — Flat & WCAG 2.2 AA)

تلتزم الشاشة بأسطح مسطحة تماماً (`Zero Gradients` و`Zero Drop Shadows`) مع اعتماد حدود بسمك `1px` للفصل البصري:

| الرمز (Token) | الوضع الفاتح (Light) | الوضع الداكن (Dark) | الاستخدام الرئيسي |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الـ `Scaffold` العامة |
| `surface` | `#FFFFFF` | `#161B22` | البطاقات، الشريط العلوي، القائمة الجانبية، الجدول |
| `subtle` | `#EEF2F6` | `#1F2630` | رأس الجدول، الصفوف المتناوبة، حالة التمرير |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص الرئيسية والأرقام |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | العناوين الفرعية، العملات، العناصر المقفلة |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والجدول والفواصل |
| `borderControl` | `#858E98` | `#6E7681` | حدود الأزرار وحقول الإدخال وحدود التمرير |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | زر التصفية الأساسي ومؤشر التبويب النشط |
| `focusRing` | `#0550AE` | `#79C0FF` | حدود التركيز (`2px`) لحقول التاريخ |
| `info` / `onInfo` | `#FFDDF4FF` (`#DDF4FF`) / `#0550AE` | `#12263A` / `#79C0FF` | شريط حداثة البيانات والعنصر النشط في القائمة |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | تنبيه خطأ التحقق من نطاق التاريخ |

### ب. الخطوط والطباعة (Typography)

- **الخط الأساسي للنصوص العربية والإنجليزية:** `IBM Plex Sans Arabic`
  - `display`: حجم `24px`، وزن `w600`، ارتفاع سطر `1.35`.
  - `heading`: حجم `18px`، وزن `w600`، ارتفاع سطر `1.4`.
  - `body`: حجم `14px`، وزن `w400`، ارتفاع سطر `1.5`.
  - `label`: حجم `13px`، وزن `w500`، ارتفاع سطر `1.4`.
  - `caption`: حجم `12px`، وزن `w400`، ارتفاع سطر `1.4`.
- **الخط الرقمي والمعرّفات:** `IBM Plex Mono` مع تفعيل ميزة `FontFeature.tabularFigures()` لضمان محاذاة الأعمدة الرقمية والمبالغ المالية بدقة داخل بطاقات المؤشرات والجدول.

### ج. المسافات والانحناءات (Spacing & Radii)

- **مقياس المسافات (`AppSpacing`):**
  - `xs = 4px` (بين التسمية والحقل، وبين القيمة والعملة).
  - `sm = 8px` (الحشو العمودي للأزرار والخلايا، والفجوات الصغيرة).
  - `md = 12px` (الحشو الأفقي للخلايا، شريط التنبيه، وحشو القائمة الجانبية).
  - `lg = 16px` (الفجوة العمودية القياسية بين أقسام الشاشة وداخل البطاقات).
  - `xl = 24px` (الهامش الداخلي المحيط بمنطقة المحتوى الرئيسية).
- **الاستدارة (`AppRadii`):**
  - `control = 6px` (الأزرار وحقول الإدخال وعناصر القائمة الجانبية).
  - `card = 6px` (البطاقات والجدول وشريط التنبيه).
  - `pill = 9999px` (شارة النطاق ومبدّل اللغة وأفاتار المستخدم).

### د. التأثيرات الانتقالية (Animations & State Transitions)

1. **طي وتوسيع القائمة الجانبية (`AnimatedContainer`):**
   - المدة: `180ms`، المنحنى: `Curves.easeOut`.
   - ينتقل العرض بسلاسة بين `250px` و`0px` مع قص المحتوى الزائد (`Clip.hardEdge`).
2. **حالات التمرير والتبديل السريعة (`AnimatedContainer`):**
   - المدة: `100ms` في أزرار التحكم (`_OutlinedControlIconButton`)، شرائح اللغة (`_LanguageChip`)، عناصر القائمة الجانبية (`_SidebarNavItem`)، زر التحديث اليدوي (`ManualRefreshButton`)، وبطاقات المؤشرات (`KpiSummaryCard`).
3. **التفاعل مع زر التصفية الأساسي (`AnimatedOpacity`):**
   - المدة: `100ms`، انتقال الشفافية بين `1.0` و`0.9` عند مرور المؤشر.
4. **مؤشر التحميل اليدوي (`ManualRefreshButton`):**
   - تبديل فوري بين أيقونة `Icons.refresh` ومؤشر تقدم دائري (`CircularProgressIndicator`) بمدة محاكاة `650ms`.
