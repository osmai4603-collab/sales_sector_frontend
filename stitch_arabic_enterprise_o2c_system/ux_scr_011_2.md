# التوثيق التقني لشاشة مرتجعات المبيعات (`UX-SCR-011`)

> **المعرف:** `UX-SCR-011`  
> **اسم الشاشة:** مرتجعات المبيعات (Sales Returns)  
> **المصدر البرمجي المرجعي:** `flutter/sales_returns_screen.dart`  
> **الوثيقة المرجعية المرتبطة:** `screens/sales-returns/SalesReturns.html`

---

## 1. هدف الشاشة (Screen Objective)

تهدف شاشة **مرتجعات المبيعات (`SalesReturnsScreen`)** إلى إدارة دورة حياة طلبات الإرجاع التجارية من لحظة إنشاء الطلب وحتى إغلاقه، سواء بإكماله وإصدار إشعار دائن تلقائي أو برفضه مع توثيق السبب.

تتيح الشاشة للمستخدم:

- استعراض قائمة طلبات المرتجعات المرتبطة بالفواتير (`SalesReturnsListTable`) والاختيار بينها لعرض تفاصيلها.
- متابعة حالة كل مرتجع عبر مؤشر مراحل تفاعلي رباعي الخطوات (`ReturnLifecycleStepperCard`): `تم الطلب` -> `معتمد` -> `تم الفحص` -> `مكتمل` (أو حالة `مرفوض`).
- فحص بنود الأصناف المرتجعة والكميات وأسباب الإرجاع وحالة الفحص لكل بند (`ReturnLinesTable`).
- تنفيذ إجراءات التقدم في دورة الحياة (اعتماد، تأكيد الفحص، إكمال المرتجع مع توليد رقم إشعار دائن تلقائياً) أو رفض المرتجع عبر نافذة حوارية مخصصة (`RejectReturnDialog`) تتضمن عداد أحرف حي بحد أقصى 500 حرف.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على هيكل متجاوب ثنائي اللغة (`RTL` للعربية و`LTR` للإنجليزية)، مع نقطة توقف رئيسية للعمود الجانبي عند `1024px`:

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── ReturnsTopUtilityBar (شريط علوي ثابت بارتفاع 56px)
        └── Expanded
            └── Row (crossAxisAlignment: stretch)
                ├── ReturnsNavigationSidebar (يظهر بعرض 250px عند _isSidebarOpen && width >= 1024)
                └── Expanded
                    └── SingleChildScrollView (padding: 24px)
                        └── Center → ConstrainedBox (maxWidth: 1440px)
                            └── Column (crossAxisAlignment: stretch)
                                ├── ReturnsPageHeader (عنوان الشاشة + زر طلب مرتجع جديد)
                                ├── SalesReturnsListTable (جدول قائمة المرتجعات)
                                ├── ReturnLifecycleStepperCard (بطاقة مراحل دورة الحياة + شريط التنبيه)
                                ├── ReturnLinesTable (جدول بنود الأصناف المرتجعة)
                                └── ReturnActionBar (شريط أزرار الإجراءات: رفض / تقدم المرحلة)
```

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. طبقة التصميم والنماذج (Tokens & Domain Models)

- **`ReturnsPalette`:** لوحة ألوان غير قابلة للتغيير تدعم الوضعين الفاتح (`ReturnsPalette.light`) والداكن (`ReturnsPalette.dark`) وفق معيار التباين `WCAG 2.2 AA`.
- **`ReturnsSpacing` & `ReturnsRadii` & `ReturnsMotion`:** ثوابت المسافات (`4, 8, 12, 16, 24, 32`)، استدارة الحواف (`6px` للأزرار والبطاقات، `9999px` للشارات)، ومدد الانتقال الحركي (`100ms`, `180ms`, `150ms`).
- **`ReturnsTypography`:** أنماط النصوص المعتمدة على `IBM Plex Sans Arabic` للنصوص و`IBM Plex Mono` للأرقام والرموز مع `tabularFigures()`.
- **النماذج (`Models`):** `ReturnsLanguage`، `ReturnLifecycleStatus` (`requested, approved, inspected, completed, rejected`)، `ReturnInspectionStatus` (`pending, passed, rejected`)، `ReturnsScopeModel`، `ReturnsNavItemModel`، `ReturnLineModel`، `SalesReturnModel`، و`SalesReturnsData`.

### ب. المكونات البنائية (Widgets)

1. **`ReturnsTopUtilityBar`:**
   - يضم زر طي/توسيع القائمة الجانبية (`ReturnsIconButton`)، عنوان النظام، وشارة النطاق التشغيلي (`tenantId` و`companyId` عند `>= 900px`).
   - يضم في الجهة المقابلة: `_LanguageTogglePill` لتبديل اللغة، `ReturnsIconButton` لتبديل السمة الفاتحة/الداكنة، و`_UserProfileButton` (يعرض الاسم عند `>= 640px`).
2. **`ReturnsNavigationSidebar`:**
   - عمود تنقل بعرض `250px` مقسم إلى قسمين: "النطاق التشغيلي الجاهز" (`ready`) و"العمليات التجارية" (`commerce`) عبر عناصر `_SidebarNavTile`.
3. **`ReturnsPageHeader`:**
   - تخطيط `Wrap` يعرض عنوان الشاشة "مرتجعات المبيعات" وزر الإجراء الأساسي (`ReturnsActionButton`) لطلب مرتجع جديد.
4. **`SalesReturnsListTable`:**
   - بطاقة جدول قابلة للتمرير أفقياً (`minWidth: 920px`) بـ 5 أعمدة: رقم المرتجع، رقم الفاتورة، الحالة (`ReturnStatusBadge.fromLifecycle`)، رقم الإشعار الدائن، وتاريخ الإنشاء.
   - يستخدم `_ClickableCell` لتمييز الصف المحدد (`palette.info.withValues(alpha: 0.6)`) وتحديث العنصر المعروض في بقية البطاقات.
5. **`ReturnLifecycleStepperCard`:**
   - يعرض رقم المرتجع ورقم الفاتورة المرتبطة، وشبكة متجاوبة من 4 بطاقات `_LifecycleStepTile` (4 أعمدة عند `>= 1024px`، عمودان عند `>= 640px`، عمود واحد دون ذلك).
   - يختتم بشريط تنبيه سياقي يوضح أن إكمال المرتجع يُصدر إشعاراً دائناً تلقائياً، أو يعرض سبب الرفض عند حالة `rejected`.
6. **`ReturnLinesTable`:**
   - جدول قابل للتمرير أفقياً (`minWidth: 880px`) بـ 4 أعمدة: الصنف مع رمز `SKU`، الكمية المرتجعة، سبب الإرجاع، وحالة الفحص (`ReturnStatusBadge.fromInspection`).
7. **`ReturnActionBar`:**
   - شريط أزرار سفلي يضم زر `رفض المرتجع` (`ReturnsButtonVariant.dangerOutlined`) وزر التقدم للمرحلة التالية (`ReturnsButtonVariant.primary`) بنص وأيقونة ديناميكيين حسب المرحلة الحالية.
8. **`RejectReturnDialog`:**
   - نافذة حوارية (`Dialog` بعرض أقصى `460px`) لتأكيد رفض المرتجع، تحتوي على تحذير نهائية الإجراء، حقل إدخال نصي متعدد الأسطر (`maxLines: 4, maxLength: 500`) مع عداد أحرف حي (`$_charCount/500`)، وزرّي `إلغاء` و`تأكيد الرفض`.

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تدير `SalesReturnsScreen` الحالة محلياً وتستجيب لتفاعلات المستخدم وفق السيناريوهات التالية:

| الأداة / التفاعل | متغير الحالة المتأثر | السلوك والاستجابة |
| :--- | :--- | :--- |
| **تبديل اللغة (`_LanguageTogglePill`)** | `_language` (`ar` / `en`) | يقلب اتجاه الشاشة فوراً (`RTL` / `LTR`) ويحدّث جميع النصوص، تسميات المراحل، وحالات الشارات. |
| **تبديل السمة (`ReturnsIconButton`)** | `_isDarkMode` (`bool`) | يبدّل الألوان بين `ReturnsPalette.light` و`ReturnsPalette.dark` مع الحفاظ على تباين `WCAG 2.2 AA`. |
| **زر القائمة الجانبية** | `_isSidebarOpen` (`bool`) | يظهر أو يخفي العمود الجانبي `ReturnsNavigationSidebar` على الشاشات الواسعة (`>= 1024px`). |
| **النقر على صف في `SalesReturnsListTable`** | `_selectedIndex` (`int`) | يحدّث الصف النشط بصرياً، ويعيد بناء `ReturnLifecycleStepperCard` و`ReturnLinesTable` و`ReturnActionBar` فوراً ببيانات المرتجع المختار. |
| **زر التقدم في المرحلة (`ReturnActionBar`)** | `_isAdvancing`، `_returns[_selectedIndex]` | يدخل في حالة تحميل لمدة `500ms`، ثم ينقل المرتجع للمرحلة التالية (`requested -> approved -> inspected -> completed`). عند الانتقال إلى `inspected` تتحول جميع البنود إلى `passed`، وعند `completed` يُولد رقم إشعار دائن تلقائياً ويظهر `SnackBar` تأكيدي. |
| **زر رفض المرتجع و`RejectReturnDialog`** | `_returns[_selectedIndex]`، `_charCount` | يفتح النافذة الحوارية؛ يبقى زر "تأكيد الرفض" معطلاً طالما النص فارغ (`trim().isEmpty`). عند التأكيد تتحول حالة المرتجع وجميع بنوده إلى `rejected` مع حفظ سبب الرفض وعرض `SnackBar`. |
| **أزرار `ReturnsActionButton` و`ReturnsIconButton`** | `_hovered`، `_pressed`، `_focused` | تستجيب لحالات التمرير والضغط والتركيز بلوحة المفاتيح عبر `FocusableActionDetector` و`MouseRegion` مع تعطيل المؤشر (`forbidden`) عند `isDisabled` أو `isLoading`. |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`ReturnsPalette`)

يعتمد التصميم على أسطح مسطحة بالكامل (`Flat Surfaces`) وحدود بسماكة `1px` دون أي تدرجات لونية:

- **الوضع الفاتح (`Light`):** خلفية لوحة العمل `#F6F8FA`، أسطح البطاقات `#FFFFFF`، السطح الثانوي `#EEF2F6`، الحدود `#D0D7DE`، النص الأساسي `#1F2328`، اللون الأساسي `#0969DA`، النجاح `#116329` على `#DAFBE1`، التحذير `#7D4E00` على `#FFF8C5`، والخطر `#A40E26` على `#FFEBE9`.
- **الوضع الداكن (`Dark`):** خلفية لوحة العمل `#0D1117`، أسطح البطاقات `#161B22`، السطح الثانوي `#1F2630`، الحدود `#30363D`، النص الأساسي `#F0F6FC`، اللون الأساسي `#4493F8`، مع درجات دلالية متوافقة مع `WCAG 2.2 AA`.

### ب. الخطوط وتنسيق البيانات (`ReturnsTypography`)

- **النصوص:** خط `IBM Plex Sans Arabic` بمقاسات متدرجة (`24px` للعنوان الرئيسي، `18px` للعناوين الفرعية، `14px` للمتن، `13px` للتسميات، و`12px` للنصوص الثانوية والشارات).
- **الأرقام والرموز:** خط `IBM Plex Mono` مع `FontFeature.tabularFigures()` لأرقام المرتجعات والفواتير والإشعارات الدائنة والتواريخ ورموز `SKU` وعداد الأحرف.

### ج. المسافات والاستدارة (`ReturnsSpacing` & `ReturnsRadii`)

- **المسافات:** نظام مضاعفات `4px` (`4, 8, 12, 16, 24, 32`)؛ حشوة المحتوى الرئيسي `24px`، والفراغات بين البطاقات الرئيسية `16px`.
- **الاستدارة:** `6px` لعناصر التحكم والبطاقات والجداول والنوافذ الحوارية، و`9999px` لشارات الحالة ومبدّل اللغة وأيقونة التنبيه.

### د. الحركات والانتقالات (`ReturnsMotion`)

- **تبديل الحالات (`stateChange`):** `100ms` مع منحنى `Curves.easeOut` في `AnimatedContainer` لبطاقات المراحل (`_LifecycleStepTile`) والأزرار ومبدّل اللغة وعناصر القائمة الجانبية.
- **ظهور واختفاء الأسطح (`surfaceEnter` / `surfaceExit`):** `180ms` للدخول و`150ms` للخروج مع منحنى `Curves.easeOut`.
- **محاكاة تنفيذ الإجراء:** مهلة `500ms` عند التقدم في دورة حياة المرتجع مع عرض `CircularProgressIndicator` بسمك `2px` داخل الزر.
