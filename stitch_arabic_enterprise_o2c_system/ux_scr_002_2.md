# التوثيق التقني لشاشة إدارة العملاء (`UX-SCR-002 — CustomersManagement`)

**ملف التنفيذ المصدري (Flutter/Dart):** `flutter/customers_management_screen.dart`  
**الشاشة المرجعية (HTML):** `screens/customers-management/CustomersManagement.html`

---

## 1. هدف الشاشة (Screen Objective)

تُمكّن شاشة **إدارة العملاء** فرق المبيعات والعمليات التجارية من استعراض سجل العملاء المسجلين ضمن النطاق التشغيلي للشركة والمستأجر (`CustomersScopeModel`)، والبحث الفوري برمز العميل أو اسمه (عربي/إنجليزي)، وتصفية القائمة حسب الحالة التشغيلية للعميل (`الكل`، `نشط`، `موقوف`، `محظور`). كما تتيح الشاشة معاينة الملف التفصيلي للعميل المحدد (المعرّفات، العملة الافتراضية، مهلة السداد بالأيام، وعناوين الفوترة والتوصيل) مع إمكانية إنشاء عميل جديد عبر درج جانبي منزلق (`CreateCustomerSlideOverDrawer`) وتغيير حالة العميل عبر نافذة تأكيد تحذيرية (`StatusChangeConfirmModal`) تمنع إنشاء عروض أسعار أو أوامر بيع جديدة عند إيقاف العميل أو حظره.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على تخطيط متجاوب ثنائي الاتجاه (`Directionality` يتبدّل ديناميكياً بين `TextDirection.rtl` للعربية و`TextDirection.ltr` للإنجليزية) ضمن `Scaffold` بخلفية مسطحة (`palette.canvas`)، ويتوزع الهيكل البنائي على النحو التالي:

1. **الشريط العلوي الثابت (`CustomersTopUtilityBar`)**:
   - يمتد بعرض الشاشة الكامل بارتفاع `56px` في أعلى `Column` الرئيسي.
2. **منطقة العمل الوسطى (`Expanded` -> `Stack`)**:
   - **الطبقة الأساسية (`LayoutBuilder` -> `Row`)**:
     - **القائمة الجانبية للتنقل (`CustomersNavigationSidebar`)**: تظهر بعرض ثابت `250px` عندما يكون عرض الشاشة `>= 1024px` وتكون حالة `_isSidebarOpen == true`.
     - **محتوى العمل الرئيسي (`Expanded` -> `SingleChildScrollView` -> `Center` -> `ConstrainedBox(maxWidth: 1440)`)**: يحتوي على `Column` رأسي بمسافات داخلية `24px` (`CustomersSpacing.xl`) يضم:
       1. رأس الصفحة (`CustomersPageHeader`).
       2. شريط البحث والتصفية (`CustomersFilterToolbar`).
       3. جدول بيانات العملاء مع التصفح (`CustomersDataTable`).
       4. بطاقة ملف العميل المحدد (`CustomerProfileCard`) وتظهر شرطياً عندما يكون `_selectedCustomer != null`.
   - **طبقة الدرج الجانبي المنزلق (`Positioned.directional`, `end: 0`)**:
     - يعرض `CreateCustomerSlideOverDrawer` فوق المحتوى عند تفعيل `_isCreateDrawerOpen`.
   - **طبقة نافذة التأكيد (`Positioned.fill`)**:
     - يعرض `StatusChangeConfirmModal` فوق طبقة التعتيم (`palette.backdrop`) في منتصف الشاشة عند تفعيل `_isStatusModalOpen`.

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Data Models)

يتم فصل البيانات بالكامل عن طبقة العرض عبر حقن `CustomersManagementData` في `CustomersManagementScreen`:

- **`CustomersScopeModel`**: بيانات المستأجر (`tenantId`)، الشركة (`companyId`)، اسم المستخدم بالعربية والإنجليزية، والحرف الأول للأفاتار (`userInitial`).
- **`CustomersNavItemModel`**: عناصر القائمة الجانبية (`id`، التسمية بالعربية والإنجليزية، الأيقونة، وحالة القفل `isLocked`).
- **`CustomerAddressModel`**: عنوان العميل (`id`، النص بالعربية والإنجليزية، ومؤشر `isBillingDefault`).
- **`CustomerModel`**: السجل الكامل للعميل (`uuid`، `code`، `nameAr`، `nameEn`، `defaultCurrency`، `paymentDays`، `status` من نوع `CustomerStatus`، `createdDate`، وقائمة `addresses`) مع دالة `copyWith` لتحديث الحالة دون تعديل الكائن الأصلي.
- **`CustomersManagementData`**: الحزمة الرئيسية المحقونة وتضم النطاق، قوائم التنقل (`readyNavItems`, `commercialNavItems`)، قائمة `customers`، وإعدادات الترقيم (`pageSize`, `totalRecords`, `totalPages`).

### ب. شجرة الودجات المستقلة (Widget Tree)

| اسم الودجت | النوع | الوظيفة ومكان التوضع |
| :--- | :--- | :--- |
| `CustomersManagementScreen` | `StatefulWidget` | الودجت الجذر لإدارة الحالة الشاملة (الثيم، اللغة، القائمة الجانبية، البحث، الفلترة، التحديد، الدرج، النافذة المنبثقة). |
| `CustomersTopUtilityBar` | `StatelessWidget` | الشريط العلوي؛ يحتوي على `_UtilityIconButton` (لطي القائمة وتبديل الثيم)، عنوان النظام، `_ScopePillBadge`، `_LanguageSwitcherPill`، و`_UserAvatarChip`. |
| `CustomersNavigationSidebar` | `StatelessWidget` | القائمة الجانبية المقسمة إلى قسمي «النطاق التشغيلي الجاهز» و«العمليات التجارية» عبر ودجت `_SidebarNavTile`. |
| `CustomersPageHeader` | `StatelessWidget` | رأس الصفحة باستخدام `Wrap`؛ يعرض العنوان الرئيسي وزر `_PrimaryButton` («إنشاء عميل جديد»). |
| `CustomersFilterToolbar` | `StatelessWidget` | شريط الفلترة؛ يضم حقل البحث النصي (`TextField`) وقائمة منسدلة (`DropdownButton<CustomerStatusFilter>`) لاختيار الحالة. |
| `CustomersDataTable` | `StatelessWidget` | جدول العملاء المكون من صف الرأس (`_HeaderCell`)، صفوف البيانات التفاعلية (`_CustomerTableRow` و`_DataCell` و`_ViewRowLink`)، وشارات الحالة (`CustomerStatusBadge`)، إضافةً إلى شريط الترقيم (`_PaginationIconButton`). |
| `CustomerProfileCard` | `StatelessWidget` | بطاقة تفاصيل العميل المحدد؛ تعرض الرأس، زر `_DangerActionButton` («تغيير الحالة»)، تفاصيل التعريف والدفع، وقائمة العناوين مع تمييز العنوان الافتراضي للفوترة. |
| `CreateCustomerSlideOverDrawer` | `StatefulWidget` | درج جانبي بحد أقصى للعرض `480px` لإنشاء عميل جديد باستخدام حقول `_DrawerInputField`، قائمة العملة (`SAR`، `USD`، `EUR`)، خيار `Checkbox` لعنوان الفوترة الافتراضي، وزرَي `_SecondaryButton` و`_PrimaryButton`. |
| `StatusChangeConfirmModal` | `StatelessWidget` | نافذة تأكيد مركزية بحد أقصى للعرض `440px` تحتوي على أيقونة تحذير، نص التنبيه، وزرَي الإلغاء (`_SecondaryButton`) والتأكيد (`_DangerActionButton`). |

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

1. **الشريط العلوي (`CustomersTopUtilityBar`)**:
   - **زر القائمة (`_UtilityIconButton`)**: يبدّل `_isSidebarOpen` لإظهار أو إخفاء القائمة الجانبية على شاشات سطح المكتب (`>= 1024px`).
   - **مبدّل اللغة (`_LanguageSwitcherPill`)**: يبدّل `_language` بين `CustomersLanguage.ar` و`CustomersLanguage.en`، ما يعكس `TextDirection` وجميع النصوص فوراً.
   - **مبدّل الثيم (`_UtilityIconButton`)**: يبدّل `_isDarkMode` بين `CustomersPalette.light` و`CustomersPalette.dark`.

2. **القائمة الجانبية (`CustomersNavigationSidebar` و`_SidebarNavTile`)**:
   - العناصر النشطة (`isActive`) تأخذ تمييزاً فورياً بلون المعلومات (`palette.info`).
   - العناصر المقفلة (`isLocked == true`) تُعطل النقر (`onTap: null`) ويظهر مؤشر الفأرة بصيغة المنع (`SystemMouseCursors.forbidden`) مع لون باهت وارتفاع مضغوط (`32px` بدلاً من `36px`).

3. **شريط البحث والتصفية (`CustomersFilterToolbar`)**:
   - تحديث حقل البحث (`onSearchChanged`) يحدّث `_searchQuery` ويفلتر `_customers` فورياً بالمطابقة غير الحساسة لحالة الأحرف على `code` و`nameAr` و`nameEn`.
   - اختيار قيمة من `DropdownButton` يحدّث `_statusFilter` (`all`, `active`, `suspended`, `blocked`)، وإذا خرج العميل المحدد من نتائج الفلترة يتم اختيار أول عميل متاح تلقائياً.

4. **جدول العملاء (`CustomersDataTable` و`_CustomerTableRow`)**:
   - النقر على أي صف أو على رابط `_ViewRowLink` («عرض») يحدّث `_selectedCustomerCode` ويعكس البيانات مباشرة في `CustomerProfileCard`.
   - زرا التنقل بين الصفحات (`_PaginationIconButton`) يتعطلان تلقائياً عند بلوغ الصفحة الأولى أو الأخيرة (`onPressed == null`).

5. **بطاقة الملف الشخصي ونافذة تأكيد الحالة (`CustomerProfileCard` و`StatusChangeConfirmModal`)**:
   - الضغط على «تغيير الحالة» يفتح `StatusChangeConfirmModal`.
   - تأكيد التغيير يستدعي `_handleConfirmStatusChange` لتدوير حالة العميل (`active` -> `suspended` -> `blocked` -> `active`) داخل القائمة مع إطلاق رد النداء `onChangeCustomerStatus`.

6. **درج إنشاء العميل (`CreateCustomerSlideOverDrawer`)**:
   - يولد رمزاً مقترحاً تلقائياً (`CUST-1043` وما يليه) وقيمة افتراضية لمهلة السداد (`30` يوماً) والعملة (`SAR`).
   - عند الحفظ (`_submit`)، يُنشأ كائن `CustomerModel` جديد بحالة `CustomerStatus.active` ويُدرج في بداية القائمة مع تحديده وإغلاق الدرج تلقائياً واستدعاء `onCreateCustomer`.

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`CustomersPalette` — WCAG 2.2 AA)

تلتزم الشاشة بالأسطح المحايدة المسطحة وحدود `1px` بدون أي تدرجات لونية زخرفية (`zero decorative gradients`):

| الدور اللوني | الوضع الفاتح (`light`) | الوضع الداكن (`dark`) | الاستخدام |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الـ `Scaffold` الرئيسية |
| `surface` | `#FFFFFF` | `#161B22` | البطاقات، الجدول، الشريط العلوي، الدرج، والنافذة المنبثقة |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص الرئيسية والعناوين |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | التسميات الفرعية وتلميحات الإدخال |
| `subtle` | `#EEF2F6` | `#1F2630` | خلفية الصفوف المتناوبة (`0.5 alpha`) وحالات التحويم |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والجدول والفواصل |
| `borderControl` | `#858E98` | `#6E7681` | حدود الأزرار وحقول الإدخال |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | أزرار الإجراءات الأساسية والروابط |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز بسمك `2px` لحقول الإدخال والأزرار |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | عنصر القائمة النشط، الصف المحدد، وأفاتار المستخدم |
| `success` / `onSuccess` | `#DAFBE1` / `#116329` | `#12261E` / `#3FB950` | شارة الحالة «نشط» |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2D2206` / `#D29922` | شارة الحالة «موقوف» |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | شارة الحالة «محظور» وزر تغيير الحالة وأيقونة التحذير |
| `backdrop` | `#661F2328` | `#BF0D1117` | طبقة التعتيم خلف نافذة تأكيد الحالة |

### ب. الخطوط والمسافات والانحناءات (`CustomersTypography`, `CustomersSpacing`, `CustomersRadii`)

- **عائلات الخطوط**:
  - `IBM Plex Sans Arabic` للنصوص العربية والإنجليزية: `display` (`24px`, `w600`, `1.35`)، `heading` (`18px`, `w600`, `1.4`)، `body` (`14px`, `w400`, `1.5`)، `label` (`13px`, `w500`, `1.4`)، `caption` (`12px`, `w400`, `1.4`).
  - `IBM Plex Mono` للأرقام والرموز والتواريخ (`numeric` بحجم `14px` ووزن `w500` مع `FontFeature.tabularFigures()` وعرض فرض اتجاه `TextDirection.ltr` لضمان محاذاة الأعمدة الرقمية).
- **المسافات (`CustomersSpacing`)**: سلم قياسي ثابت (`xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=24`, `xxl=32`).
- **انحناء الحواف (`CustomersRadii`)**: `6px` للبطاقات وعناصر التحكم (`card`, `control`) و`9999px` للشارات الدائرية (`pill`).

### ج. الحالات البصرية والانتقالات (Visual States & Transitions)

- **التحويم (`Hover`)**: تستخدم عناصر التحكم (`_UtilityIconButton`, `_SecondaryButton`, `_SidebarNavTile`, `_CustomerTableRow`, `_PaginationIconButton`, `_UserAvatarChip`) انتقالاً ناعماً عبر `AnimatedContainer` بمدة `120ms` للتحول إلى لون `palette.subtle`، بينما تستخدم أزرار الإجراءات الممتلئة (`_PrimaryButton`, `_DangerActionButton`) تغييراً في الشفافية (`AnimatedOpacity` إلى `0.9` خلال `120ms`).
- **التركيز (`Focus`)**: عبر `FocusableActionDetector` يرتفع سمك الإطار في `_UtilityIconButton` و`_PrimaryButton` من `1px` إلى `2px` بلون `palette.focusRing`، كما تتحول حدود حقول الإدخال (`TextField`) عند التركيز إلى `2px` بلون `palette.focusRing`.
- **تحديد الصفوف والتناوب (Selection & Zebra Striping)**: الصف المحدد يظهر بخلفية `palette.info.withValues(alpha: 0.6)`، والصفوف الزوجية/الفردية تتناوب بلمسة `palette.subtle.withValues(alpha: 0.5)` لسهولة القراءة الأفقية.
- **روابط الجدول**: يظهر تسطير (`TextDecoration.underline`) على نص «عرض» في `_ViewRowLink` عند التحويم فقط.
