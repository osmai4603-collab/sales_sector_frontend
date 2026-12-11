# التوثيق التقني: شاشة متأخرات التسليم (`UX-SCR-010`)

- **اسم الشاشة البرمجي:** `ReportsFulfillmentBacklogScreen`
- **نموذج البيانات المحقون:** `FulfillmentBacklogData`
- **نظام التصميم المرجعي:** `Sales Backend O2C — Design System (WCAG 2.2 AA)`

---

## 1. هدف الشاشة (Screen Objective)

تُمثّل شاشة **متأخرات التسليم (`UX-SCR-010`)** التبويب التشغيلي الثاني ضمن مركز تقارير العمليات وأعمار الديون، وتهدف إلى تمكين فرق المبيعات واللوجستيات من متابعة أوامر البيع المؤكدة التي لم يكتمل تسليمها بعد.

تهدف الشاشة إلى تحقيق الوظائف التالية:

1. **رصد فجوات التسليم (Fulfillment Gaps):** عرض مقارنة واضحة بين الكمية المطلوبة (`requestedQty`)، والكمية المُسلّمة (`deliveredQty`)، والكمية المتبقية (`remainingQty`) لكل أمر بيع.
2. **تصنيف حالة التسليم بصرياً:** التمييز الفوري بين الأوامر ذات **التسليم الجزئي (`partial`)** والأوامر التي لا تزال **بانتظار التسليم (`pending`)** عبر شارات دلالية (`DeliveryStatusBadge`).
3. **الشفافية التشغيلية (NFR-005):** تنبيه المستخدم إلى أن أرقام التقرير تعتمد على إسقاطات شبه آنية مع توفير زر **تحديث يدوي** لإعادة الاستعلام.
4. **التنقل بين تقارير المجموعة:** إتاحة الانتقال المباشر بين `ملخص المبيعات` و`متأخرات التسليم` و`أعمار الديون التجارية` عبر شريط التبويبات الموحد.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على هيكل سطحي متجاوب (`LayoutBuilder` بنقطة تحول `1024px`) محاط بـ `Directionality` (`RTL`/`LTR`) و`Scaffold` بخلفية `palette.canvas`.

### الشجرة البنائية العليا (Widget Hierarchy)

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── BacklogTopUtilityBar (ارتفاع ثابت 56px)
        └── Expanded
            └── LayoutBuilder (isDesktop: maxWidth >= 1024)
                └── Row (crossAxisAlignment: CrossAxisAlignment.stretch)
                    ├── BacklogNavigationSidebar (عرض ثابت 250px، يظهر عند isDesktop && _isSidebarOpen)
                    └── Expanded (منطقة المحتوى الرئيسية)
                        └── SingleChildScrollView (padding: 24px)
                            └── Center
                                └── ConstrainedBox (maxWidth: 1440px)
                                    └── Column (crossAxisAlignment: CrossAxisAlignment.stretch)
                                        ├── Wrap (العنوان الرئيسي + BacklogRefreshButton)
                                        ├── SizedBox (height: 16px)
                                        ├── BacklogFreshnessInfoBanner (شريط تنبيه حداثة البيانات)
                                        ├── SizedBox (height: 16px)
                                        ├── BacklogReportTabsBar (شريط التبويبات الثلاث)
                                        ├── SizedBox (height: 16px)
                                        └── FulfillmentBacklogTable (جدول متأخرات التسليم أفقي التمرير)
```

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Injected Data Models)

- `BacklogScopeModel`: بيانات المستأجر والشركة والمستخدم الحالي.
- `BacklogNavItemModel`: عناصر القائمة الجانبية للوحدات الجاهزة (3 عناصر) والمقفلة (7 عناصر).
- `FulfillmentBacklogRowModel`: نموذج صف متأخرات التسليم (`orderNumber`, `customerNameAr`, `customerNameEn`, `orderDate`, `requestedQty`, `deliveredQty`, `remainingQty`, `status`).
- `FulfillmentBacklogData`: النموذج الجذري المحقون في `ReportsFulfillmentBacklogScreen`.

### ب. المكونات المرئية (UI Widgets)

1. **الشريط العلوي (`BacklogTopUtilityBar`):**
   - `_UtilityIconButton` (طي/توسيع القائمة وتبديل الثيم)، `_ScopePillBadge`، `_LanguageSwitcherPill` (`_LanguagePillOption`)، و`_UserAvatarChip`.
2. **القائمة الجانبية (`BacklogNavigationSidebar`):**
   - 3 عناصر `_SidebarNavTile` جاهزة + فاصل `Divider` + 7 عناصر `_SidebarNavTile` مقفلة.
3. **رأس الصفحة (`Wrap`):**
   - نص العنوان الرئيسي (`تقارير العمليات وأعمار الديون`).
   - `BacklogRefreshButton` (زر التحديث اليدوي).
4. **شريط حداثة البيانات (`BacklogFreshnessInfoBanner`):**
   - أيقونة `Icons.info_outline` ونص التنبيه التشغيلي بلون `palette.info`.
5. **شريط التبويبات (`BacklogReportTabsBar`):**
   - 3 أزرار `_ReportTabButton` (`ملخص المبيعات`، `متأخرات التسليم` [نشط افتراضياً]، `أعمار الديون التجارية`).
6. **جدول متأخرات التسليم (`FulfillmentBacklogTable`):**
   - صف الرأس مكوّن من 7 خلايا `_HeaderCell` (`رقم أمر البيع` `140px`، `العميل` `240px`، `تاريخ الأمر` `120px`، `الكمية المطلوبة` `120px`، `الكمية المُسلّمة` `120px`، `الكمية المتبقية` `120px`، `حالة التسليم` `150px`).
   - صفوف البيانات `_BacklogTableRow`، وكل صف يحتوي على 7 خلايا `_DataCell` مع شارة `DeliveryStatusBadge` في العمود الأخير.

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تُدار حالة الشاشة داخل `_ReportsFulfillmentBacklogScreenState` مع دعم ربط ردود النداء الخارجية (`onRefresh`, `onTabChanged`, `onNavigate`, `onSelectOrder`):

| الأداة / المكون | الحالات المدعومة (States) | السلوك والتغيّر عند التفاعل |
| :--- | :--- | :--- |
| **`BacklogRefreshButton`** | `idle`, `hovered`, `focused`, `refreshing` | عند التمرير تتغير الخلفية إلى `subtle`، وعند التركيز تظهر حدود `focusRing` بسمك `2px`. عند النقر يدخل حالة `_isRefreshing = true` (مؤشر `progress` + `CircularProgressIndicator` بحجم `16x16` وتعطيل النقر) حتى يكتمل `widget.onRefresh` أو المهلة الافتراضية `500ms`. |
| **`BacklogReportTabsBar` & `_ReportTabButton`** | `selected`, `hovered`, `default` | التبويب النشط يظهر بلون `primary` مع حد سفلي `2px`؛ التبويبات الأخرى تظهر بلون `onSurface` عند التمرير و`onSurfaceSecondary` افتراضياً. النقر يحدّث `_activeTab` ويستدعي `widget.onTabChanged`. |
| **`_BacklogTableRow`** | `default`, `striped`, `hovered`, `clickable` | الصفوف الفردية تأخذ خلفية `subtle` بشفافية `0.5`. عند التمرير تتغير الخلفية إلى `subtle` بالكامل. إذا تم تمرير `onSelectOrder` يتحول المؤشر إلى `click` وتُمرّر بيانات الصف عند النقر. |
| **`DeliveryStatusBadge`** | `partial`, `pending` | - **`partial` (`تسليم جزئي`):** خلفية `warning`، نص وأيقونة `Icons.schedule` بلون `onWarning`.<br>- **`pending` (`بانتظار التسليم`):** خلفية `info`، نص وأيقونة `Icons.pending_actions_outlined` بلون `onInfo`. |
| **`_SidebarNavTile`** | `active`, `hovered`, `default`, `locked` | العناصر الجاهزة تستجيب للتمرير والنقر وتستدعي `widget.onNavigate`؛ العناصر المقفلة تعرض مؤشر `forbidden` ولا تستجيب للنقر. |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان (`BacklogPalette` — Flat & WCAG 2.2 AA)

تلتزم الشاشة بأسطح مسطحة (`Zero Gradients` و`Zero Drop Shadows`) مع حدود `1px`:

| الرمز (Token) | الوضع الفاتح (Light) | الوضع الداكن (Dark) | الاستخدام الرئيسي |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة العامة |
| `surface` | `#FFFFFF` | `#161B22` | الشريط العلوي، القائمة الجانبية، الجدول |
| `subtle` | `#EEF2F6` | `#1F2630` | رأس الجدول، الصفوف المتناوبة، التمرير |
| `onSurface` / `onSurfaceSecondary` | `#1F2328` / `#57606A` | `#F0F6FC` / `#9198A1` | النصوص الرئيسية والتواريخ والعناصر المقفلة |
| `borderDefault` / `borderControl` | `#D0D7DE` / `#858E98` | `#30363D` / `#6E7681` | حدود الجدول والأزرار |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | التبويب النشط |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز (`2px`) |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | شريط التنبيه، العنصر النشط، شارة `بانتظار التسليم` |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2D2206` / `#D29922` | شارة `تسليم جزئي` |

### ب. الخطوط والطباعة (`BacklogTypography`)

- **النصوص العربية والإنجليزية:** `IBM Plex Sans Arabic` (`display: 24px w600`، `heading: 18px w600`، `body: 14px w400`، `label: 13px w500`، `caption: 12px w400`).
- **الأرقام والمعرّفات (`orderNumber`, `orderDate`, الكميات):** `IBM Plex Mono` (`14px w500` و`w600` للكمية المتبقية) مع `FontFeature.tabularFigures()` واتجاه `LTR` صريح.

### ج. المسافات والانحناءات (`BacklogSpacing` & `BacklogRadii`)

- **المسافات:** `xs = 4px`، `sm = 8px`، `md = 12px`، `lg = 16px`، `xl = 24px`، `xxl = 32px`.
- **الاستدارة:** `control = 6px`، `card = 6px`، `pill = 9999px` (لشارات الحالة والنطاق ومبدّل اللغة).

### د. التأثيرات الانتقالية (Animations & State Transitions)

1. **انتقالات التمرير والتركيز (`AnimatedContainer` — `120ms`):**
   - مطبّقة في `_UtilityIconButton`، `_LanguagePillOption`، `_UserAvatarChip`، `_SidebarNavTile`، `BacklogRefreshButton`، `_ReportTabButton`، و`_BacklogTableRow`.
2. **حالة التحديث اليدوي (`BacklogRefreshButton`):**
   - تبديل فوري بين أيقونة `Icons.refresh` ومؤشر `CircularProgressIndicator` خلال مدة التحديث غير المتزامنة.
3. **الاستجابة لتغيير العرض (`LayoutBuilder`):**
   - إظهار/إخفاء القائمة الجانبية عند نقطة التحول `1024px` وتفعيل التمرير الأفقي للجدول عند ضيق مساحة العرض.
