# التوثيق التقني: شاشة حالات انتهاء الجلسة وتنبيهات الأخطاء (`UX-SCR-001`)

- **اسم الشاشة البرمجي:** `SessionErrorStatesScreen`
- **نموذج البيانات المحقون:** `SessionErrorStatesData`
- **نظام التصميم المرجعي:** `Sales Backend O2C — Design System (WCAG 2.2 AA)`

---

## 1. هدف الشاشة (Screen Objective)

تُمثّل شاشة **حالات انتهاء الجلسة وتنبيهات الأخطاء (`UX-SCR-001`)** نموذجاً مرجعياً لمعالجة حالات الأعطال الحرجة وانقطاع المصادقة داخل نظام المبيعات والتدفق النقدي (Order-to-Cash) دون فقدان سياق عمل المستخدم.

تهدف الشاشة إلى تحقيق الوظائف التالية:

1. **إظهار تنبيهات الأخطاء العامة على مستوى النظام (`GlobalErrorAlertBanner`):** عرض أخطاء الصلاحيات أو الخادم (مثل `HTTP 403`) في شريط علوي ثابت أسفل شريط الأدوات مباشرة، مع إظهار **رمز التتبع (`correlationId`)** بشكل قابل للتحديد والنسخ الفوري لتسهيل الدعم الفني.
2. **حماية بيانات المستخدم عند انتهاء الجلسة (`SessionExpiredModalOverlay`):** حجب مساحة العمل الخلفية بطبقة معتمة مسطحة (`backdrop`) وعرض نافذة حوار مشروطة غير قابلة للإغلاق العشوائي تطمئن المستخدم إلى حفظ بياناته مؤقتاً وتطلب **إعادة المصادقة**.
3. **الحفاظ على السياق الخلفي (`UnderlyingCanvasSkeleton`):** إبقاء هيكل الشاشة الخلفية مرئياً تحت طبقة التعتيم (بدون ضبابية) للحفاظ على الوعي المكاني للمستخدم بعد إعادة المصادقة.
4. **دعم التوطين الفوري والمظهر المزدوج:** التبديل الفوري بين العربية (`RTL`) والإنجليزية (`LTR`) والمظهر الفاتح والداكن في جميع الطبقات (الشريط العلوي، شريط الخطأ، والنافذة المنبثقة).

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على تخطيط متعدد الطبقات يجمع بين `Column` الرئيسي (للشريط العلوي وشريط الخطأ) و`Stack` لتركيب النافذة المنبثقة (`Positioned.fill`) فوق مساحة العمل والهيكل الخلفي.

### الشجرة البنائية العليا (Widget Hierarchy)

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── SessionTopUtilityBar (ارتفاع ثابت 56px)
        ├── GlobalErrorAlertBanner (شرطي: يظهر عند _isBannerVisible == true)
        └── Expanded
            └── Stack
                ├── LayoutBuilder (isDesktop: maxWidth >= 1024)
                │   └── Row (crossAxisAlignment: CrossAxisAlignment.stretch)
                │       ├── SessionNavigationSidebar (عرض 250px، يظهر عند isDesktop && _isSidebarOpen)
                │       └── Expanded
                │           └── UnderlyingCanvasSkeleton (هيكل بطاقات وجدول خلفي)
                └── SessionExpiredModalOverlay (شرطي: يظهر عند _isSessionModalVisible == true)
                    └── Positioned.fill (خلفية palette.backdrop، محاذاة center)
                        └── ConstrainedBox (maxWidth: 440px)
                            └── بطاقة الحوار (padding: 24px، عنوان + وصف + زر إعادة المصادقة)
```

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Injected Data Models)

- `SessionScopeModel`: بيانات المستأجر والشركة والمستخدم الحالي.
- `SessionNavItemModel`: عناصر القائمة الجانبية للوحدات الجاهزة.
- `ErrorAlertBannerModel`: بيانات شريط الخطأ (`httpStatus`, `messageAr`, `messageEn`, `correlationId`).
- `SessionExpiredDialogModel`: نصوص نافذة انتهاء الجلسة (`titleAr`, `titleEn`, `descriptionAr`, `descriptionEn`, `actionLabelAr`, `actionLabelEn`).
- `SessionErrorStatesData`: النموذج الجذري المحقون في `SessionErrorStatesScreen`.

### ب. المكونات المرئية (UI Widgets)

1. **الشريط العلوي (`SessionTopUtilityBar`):**
   - `_UtilityIconButton` (طي/توسيع القائمة الجانبية وتبديل الثيم)، `_ScopePillBadge`، `_LanguageSwitcherPill` (`_LanguagePillOption`)، و`_UserAvatarChip`.
2. **شريط تنبيه الخطأ العام (`GlobalErrorAlertBanner`):**
   - أيقونة `Icons.error_outline` + نص رسالة الخطأ + `SelectableText` لرمز التتبع (`correlationId`) بخط `IBM Plex Mono` وتحته خط.
   - `_CopyCorrelationButton` (زر نسخ رمز التتبع مع حالة التأكيد).
   - `_DismissBannerButton` (زر إغلاق الشريط بأيقونة `Icons.close`).
3. **القائمة الجانبية (`SessionNavigationSidebar`):**
   - عنوان القسم الجاهز + عناصر `_SidebarNavTile`.
4. **الهيكل الخلفي للمحتوى (`UnderlyingCanvasSkeleton`):**
   - عنوان الصفحة الخلفية (`تقارير العمليات وأعمار الديون`).
   - شبكة متجاوبة (`LayoutBuilder` + `Wrap`) من 4 بطاقات هيكلية بارتفاع `96px`.
   - حاوية جدول هيكلية بارتفاع `320px`.
5. **طبقة نافذة انتهاء الجلسة (`SessionExpiredModalOverlay`):**
   - طبقة تغطية `Positioned.fill` بلون `palette.backdrop`.
   - بطاقة حوار بعرض أقصى `440px` تحتوي على:
     - صندوق أيقونة القفل (`40x40px`) بلون `palette.warning`.
     - عنوان النافذة ونص التوضيح.
     - زر `_ReauthPrimaryButton` (`إعادة المصادقة`).

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تُدار حالة الشاشة داخل `_SessionErrorStatesScreenState`:

| الأداة / المكون | الحالات المدعومة (States) | السلوك والتغيّر عند التفاعل |
| :--- | :--- | :--- |
| **`GlobalErrorAlertBanner`** | `visible`, `dismissed` | يظهر أعلى منطقة العمل عند `_isBannerVisible == true`. النقر على `_DismissBannerButton` يضبط `_isBannerVisible = false` فيختفي الشريط. |
| **`_CopyCorrelationButton`** | `default`, `hovered`, `focused`, `copied` | - في الحالة العادية يعرض أيقونة النسخ ونص `نسخ رمز التتبع`.<br>- عند التمرير تتغير الخلفية إلى `subtle`؛ وعند التركيز تظهر حدود `focusRing` بسمك `2px`.<br>- عند النقر ينسخ `correlationId` إلى الحافظة (`Clipboard.setData`)، ويدخل حالة `_isCorrelationCopied = true` لمدة 3 ثوانٍ (`Timer`) فتتبدل الأيقونة إلى `Icons.check` والنص إلى `تم النسخ`. |
| **`_DismissBannerButton`** | `default`, `hovered`, `focused` | عند التمرير تظهر خلفية `surface` بشفافية `0.5`؛ وعند التركيز تظهر حدود `focusRing` بسمك `2px`. النقر يغلق شريط الخطأ. |
| **`SessionExpiredModalOverlay`** | `visible`, `dismissedAfterReauth` | تبقى الطبقة حاجبةً للتفاعل الخلفي ولا تُغلق بالنقر على الخلفية المعتمة (إلزامية إعادة المصادقة). تختفي فقط بعد إتمام `_handleReauthenticate()`. |
| **`_ReauthPrimaryButton`** | `default`, `hovered`, `pressed`, `focused`, `loading` | - يدعم حالات التمرير (`opacity: 0.90`)، والضغط (`opacity: 0.85`)، والتركيز (`focusRing` بسمك `2px`).<br>- عند النقر يدخل حالة `_isReauthenticating = true` لمدة `500ms`، فيتحول المؤشر إلى `progress`، وتنخفض الشفافية إلى `0.75`، ويظهر `CircularProgressIndicator` (`16x16`) بدلاً من أيقونة الدخول، ثم تُغلق النافذة ويُستدعى `widget.onReauthenticate`. |
| **`_SidebarNavTile` و`_UtilityIconButton`** | `default`, `active`, `hovered`, `focused` | تعمل عند اختفاء طبقة الحوار الخلفية أو على الشريط العلوي لتبديل اللغة والمظهر والقائمة الجانبية. |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان (`SessionPalette` — Flat & WCAG 2.2 AA)

تلتزم الشاشة بأسطح مسطحة بدون تدرجات لونية أو ضبابية خلفية (`No Backdrop Blur`)، مع استخدام ظل وحيد خفيف لبطاقة الحوار المنبثقة لتمييزها فوق طبقة التعتيم:

| الرمز (Token) | الوضع الفاتح (Light) | الوضع الداكن (Dark) | الاستخدام الرئيسي |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة العامة |
| `surface` | `#FFFFFF` | `#161B22` | الشريط العلوي، البطاقات الخلفية، نافذة الحوار |
| `subtle` | `#EEF2F6` | `#1F2630` | شارة النطاق وحالات التمرير |
| `onSurface` / `onSurfaceSecondary` | `#1F2328` / `#57606A` | `#F0F6FC` / `#9198A1` | النصوص الرئيسية ووصف النافذة |
| `borderDefault` / `borderControl` | `#D0D7DE` / `#858E98` | `#30363D` / `#6E7681` | الحدود الهيكلية وحدود الأزرار |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | زر `إعادة المصادقة` |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز (`2px`) |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | العنصر النشط في القائمة وأفاتار المستخدم |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2D2206` / `#D29922` | أيقونة القفل في نافذة انتهاء الجلسة |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | شريط الخطأ العام (`HTTP 403`) ورمز التتبع |
| `backdrop` | `#661F2328` (40%) | `#BF0D1117` (75%) | طبقة التعتيم خلف نافذة انتهاء الجلسة |

### ب. الخطوط والطباعة (`SessionTypography`)

- **النصوص العربية والإنجليزية:** `IBM Plex Sans Arabic` (`display: 24px w600`، `heading: 18px w600`، `body: 14px w400`، `label: 13px w500`، `caption: 12px w400`).
- **رمز التتبع والمعرّفات:** `IBM Plex Mono` (`14px w500` مع `underline: true` لرمز التتبع داخل `GlobalErrorAlertBanner` و`FontFeature.tabularFigures()`).

### ج. المسافات والانحناءات (`SessionSpacing` & `SessionRadii`)

- **المسافات:** `xs = 4px`، `sm = 8px`، `md = 12px`، `lg = 16px`، `xl = 24px`، `xxl = 32px`.
- **الاستدارة:** `control = 6px`، `card = 6px`، `pill = 9999px`.

### د. التأثيرات الانتقالية (Animations & State Transitions)

1. **انتقالات الخلفية والحدود (`AnimatedContainer` — `120ms`):**
   - مطبّقة في أزرار الشريط العلوي، شرائح اللغة، زر نسخ رمز التتبع، زر إغلاق التنبيه، وعناصر القائمة الجانبية.
2. **انتقالات الشفافية (`AnimatedOpacity` — `120ms`):**
   - مطبّقة في `_ReauthPrimaryButton` للانتقال بين `1.0` (عادي)، `0.90` (تمرير)، `0.85` (ضغط)، و`0.75` (جاري إعادة المصادقة).
3. **تبديل أيقونة النسخ وحالة التحميل:**
   - تبديل فوري بين `Icons.content_copy_outlined` و`Icons.check` مع مؤقت `Timer` لإعادة الضبط بعد 3 ثوانٍ، وتبديل فوري بين أيقونة الدخول ومؤشر `CircularProgressIndicator` لمدة `500ms` عند إعادة المصادقة.
