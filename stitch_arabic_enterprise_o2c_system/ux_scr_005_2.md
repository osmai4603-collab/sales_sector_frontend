# التوثيق التقني لشاشة عروض الأسعار (`UX-SCR-005 — QuotationsWorkspace`)

**ملف التنفيذ المصدري (Flutter/Dart):** `flutter/quotations_workspace_screen.dart`  
**الشاشة المرجعية (HTML):** `screens/quotations-workspace/QuotationsWorkspace.html`

---

## 1. هدف الشاشة (Screen Objective)

تُعد شاشة **عروض الأسعار** مساحة العمل التشغيلية لمتابعة وإدارة عروض الأسعار التجارية ضمن دورة المبيعات (`Order-to-Cash`). تتيح الشاشة للمستخدم البحث برقم العرض أو اسم العميل، وتصفية العروض حسب العميل والحالة (`الكل`، `مسودة`، `مؤكد`، `منتهي الصلاحية`)، واستعراض جدول العروض، ثم فحص تفاصيل العرض المحدد في مساحة تفصيلية تضم حقول التواريخ القابلة للتعديل (`تاريخ الإصدار` و`صالح حتى`) مع التحقق من صحة ترتيب التواريخ، وجدول بنود العرض، وبطاقة الملخص المالي لتأكيد عروض المسودة، مع توضيح القيود التشغيلية الحالية (`GAP-014` وقاعدة انتهاء الصلاحية `409 ErrQuotationExpired`).

---

## 2. التخطيط العام (Layout Architecture)

تُبنى الشاشة داخل `Directionality` (يتبدّل تلقائياً بين `TextDirection.rtl` و`TextDirection.ltr`) و`Scaffold` بخلفية `palette.canvas`، وتتوزع بنيتها على النحو الآتي:

1. **الشريط العلوي الثابت (`QuotationsTopUtilityBar`)**:
   - يمتد بعرض الشاشة بارتفاع `56px` في أعلى `Column` الرئيسي.
2. **منطقة العمل الرئيسية (`Expanded` -> `LayoutBuilder` -> `Row`)**:
   - **القائمة الجانبية للتنقل (`QuotationsNavigationSidebar`)**: تظهر بعرض `250px` عندما يكون عرض الشاشة `>= 1024px` وتكون حالة `_isSidebarOpen == true`.
   - **مساحة المحتوى القابلة للتمرير (`Expanded` -> `SingleChildScrollView` -> `Center` -> `ConstrainedBox(maxWidth: 1440)`)**: تضم `Column` بمسافة داخلية `24px` (`QuotationsSpacing.xl`) يحتوي على:
     1. رأس الصفحة (`QuotationsPageHeader`).
     2. شريط البحث والفلترة (`QuotationsFilterBar`).
     3. جدول عروض الأسعار (`QuotationsListTable`) داخل `SingleChildScrollView` أفقي.
     4. شريط التنبيه المعلوماتي (`Gap014InfoBanner`).
     5. **منطقة تفاصيل العرض المحدد (`_buildDetailWorkspace`)** وتظهر شرطياً عندما يكون `_selectedQuotation != null`:
        - **على الشاشات العريضة (`>= 1024px`)**: تخطيط ثنائي الأعمدة (`Row`) بنسبة `8:4` (`Expanded(flex: 8)` للبيانات وجدول البنود، و`Expanded(flex: 4)` لبطاقة الملخص).
        - **على الشاشات الأصغر (`< 1024px`)**: تخطيط رأسي متراص (`Column`) يعرض بطاقة الحقول والبنود ثم بطاقة الملخص أسفلها.

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Data Models)

يتم حقن البيانات عبر `QuotationsWorkspaceData` لفصلها تماماً عن واجهة العرض:

- **`QuotationsScopeModel`**: بيانات المستأجر (`tenantId`)، الشركة (`companyId`)، واسم المستخدم والحرف الأول (`userInitial`).
- **`QuotationsNavItemModel`**: عناصر القائمة الجانبية مع مؤشر القفل (`isLocked`).
- **`QuotationLineModel`**: بنود عرض السعر (`id`, `sku`, `nameAr`, `nameEn`, `quantity`, `unitPriceFormatted`, `lineTotalFormatted`).
- **`QuotationModel`**: سجل عرض السعر (`number`, `customerCode`, `customerNameAr`, `customerNameEn`, `issueDate`, `validUntil`, `currencyCode`, `formattedTotal`, `subtotalFormatted`, `taxFormatted`, `grandTotalFormatted`, `status` من نوع `QuotationStatus`، وقائمة `lines`) مع دالة `copyWith` لتحديث التواريخ والحالة.

### ب. شجرة الودجات المستقلة (Widget Tree)

| اسم الودجت | النوع | الوظيفة ومكان التوضع |
| :--- | :--- | :--- |
| `QuotationsWorkspaceScreen` | `StatefulWidget` | الودجت الجذر لإدارة الثيم، اللغة، القائمة الجانبية، البحث، الفلاتر، العرض المحدد، والتحقق من التواريخ والتأكيد. |
| `QuotationsTopUtilityBar` | `StatelessWidget` | الشريط العلوي؛ يحتوي على `_UtilityIconButton`، عنوان النظام، `_ScopePillBadge`، `_LanguageSwitcherPill`، و`_UserAvatarChip`. |
| `QuotationsNavigationSidebar` | `StatelessWidget` | القائمة الجانبية المقسمة إلى «النطاق التشغيلي الجاهز» و«العمليات التجارية» عبر `_SidebarNavTile`. |
| `QuotationsPageHeader` | `StatelessWidget` | رأس الصفحة؛ يعرض عنوان «عروض الأسعار» وزر `_PrimaryButton` («عرض سعر جديد»). |
| `QuotationsFilterBar` | `StatelessWidget` | شريط الفلترة؛ يحتوي على حقل البحث النصي وقائمتين منسدلتين لاختيار العميل والحالة. |
| `QuotationsListTable` | `StatelessWidget` | جدول العروض المكوّن من صف الرأس (`_HeaderCell`)، الصفوف التفاعلية (`_QuotationTableRow` و`_DataCell`)، وشارة الحالة (`QuotationStatusBadge`). |
| `Gap014InfoBanner` | `StatelessWidget` | شريط تنبيه معلوماتي يوضح القيود غير المتاحة في الإصدار الحالي (`GAP-014`). |
| `QuotationHeaderFieldsCard` | `StatefulWidget` | بطاقة بيانات رأس العرض المحدد؛ تضم حقلين للقراءة فقط (`_ReadonlyField`) وحقلين قابلين للتعديل (`_EditableDateField`) مع رسالة خطأ التواريخ. |
| `QuotationLinesTable` | `StatelessWidget` | جدول بنود الأصناف والخدمات داخل العرض المحدد (الصنف، الكمية، سعر الوحدة، إجمالي السطر). |
| `QuotationStickySummaryCard` | `StatelessWidget` | بطاقة الملخص المالي؛ تعرض صفوف `_SummaryRow`، الإجمالي النهائي مع العملة، زر التأكيد (`_PrimaryButton`)، وتنبيه قاعدة انتهاء الصلاحية. |

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

1. **الشريط العلوي والقائمة الجانبية**:
   - يبدّل زر القائمة الجانبية `_isSidebarOpen` على الشاشات العريضة (`>= 1024px`).
   - يبدّل `_LanguageSwitcherPill` اللغة واتجاه النص (`RTL`/`LTR`) فوراً.
   - يبدّل زر الثيم `_isDarkMode` بين الوضع الفاتح والداكن.
   - العناصر المقفلة في القائمة الجانبية (`isLocked == true`) تكون معطلة النقر مع مؤشر `SystemMouseCursors.forbidden`.

2. **شريط البحث والفلترة وجدول العروض**:
   - البحث يطابق `number` و`customerNameAr` و`customerNameEn` فورياً دون حساسية لحالة الأحرف.
   - تصفية العميل والحالة (`_customerFilter`, `_statusFilter`) تعيد حساب `_filteredQuotations`، وعند اختفاء العرض المحدد من النتائج يُحدد أول عرض متاح تلقائياً.
   - النقر على أي صف في `QuotationsListTable` يحدّث `_selectedQuotationNumber` ويعكس بياناته في منطقة التفاصيل أسفل الجدول.

3. **بطاقة رأس العرض والتواريخ (`QuotationHeaderFieldsCard`)**:
   - عند تغيير العرض المحدد (`didUpdateWidget`)، يتم تحديث قيم `TextEditingController` لتاريخ الإصدار وتاريخ الانتهاء تلقائياً.
   - تعديل أي تاريخ يستدعي `_updateSelectedDates` ويفحص `_isValidDateOrder` (`validUntil >= issueDate`). إذا كان الترتيب غير صالح، تتحول حدود حقلي التاريخ إلى اللون الأحمر (`palette.onDanger`) وتظهر رسالة خطأ أسفلهما، كما يتعطل زر التأكيد.

4. **بطاقة الملخص وتأكيد العرض (`QuotationStickySummaryCard`)**:
   - يكون زر «تأكيد عرض السعر» مفعّلاً (`canConfirm == true`) **فقط** عندما تكون حالة العرض `QuotationStatus.draft` وتكون التواريخ صالحة.
   - في العروض المؤكدة (`confirmed`) أو منتهية الصلاحية (`expired`) يتعطل الزر تلقائياً لمنع التكرار أو مخالفة قاعدة `409 ErrQuotationExpired`.
   - عند الضغط على التأكيد، يدخل الزر حالة التحميل (`_isConfirming = true` مع `CircularProgressIndicator`) لمدة `400ms` ثم يحوّل حالة العرض إلى `QuotationStatus.confirmed` ويستدعي `onConfirmQuotation`.

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`QuotationsPalette` — WCAG 2.2 AA)

تلتزم الشاشة بالأسطح المسطحة وحدود `1px` بدون تدرجات لونية زخرفية:

| الدور اللوني | الوضع الفاتح (`light`) | الوضع الداكن (`dark`) | الاستخدام |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة الرئيسية |
| `surface` | `#FFFFFF` | `#161B22` | البطاقات، الجداول، الشريط العلوي، وحقول الإدخال |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص والعناوين الرئيسية |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | التسميات الفرعية والتواريخ وتلميحات البحث |
| `subtle` / `onSubtle` | `#EEF2F6` / `#1F2328` | `#1F2630` / `#F0F6FC` | رؤوس الجداول، الحقول المقروءة فقط، وشارة «مسودة» |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والجداول والفواصل |
| `borderControl` | `#858E98` | `#6E7681` | حدود الأزرار وحقول الإدخال |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | أزرار الإجراءات الأساسية |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز بسمك `2px` |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | شريط `GAP-014`، الصف المحدد، وأفاتار المستخدم |
| `success` / `onSuccess` | `#DAFBE1` / `#116329` | `#12261E` / `#3FB950` | شارة الحالة «مؤكد» |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2D2206` / `#D29922` | تنبيه قاعدة انتهاء الصلاحية في بطاقة الملخص |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | شارة «منتهي الصلاحية» وأخطاء التحقق من التواريخ |

### ب. الخطوط والمسافات والانحناءات (`QuotationsTypography`, `QuotationsSpacing`, `QuotationsRadii`)

- **الخطوط**:
  - `IBM Plex Sans Arabic` للنصوص العامة (`display: 24px`, `heading: 18px`, `body: 14px`, `label: 13px`, `caption: 12px`).
  - `IBM Plex Mono` لأرقام العروض، التواريخ، الكميات، والمبالغ (`numeric: 14px` و`heading(numeric: true)` بحجم `18px` مع `FontFeature.tabularFigures()` وفرض `TextDirection.ltr`).
- **المسافات والانحناءات**: سلم مسافات موحد (`4, 8, 12, 16, 24, 32`)، وانحناء `6px` للبطاقات وعناصر التحكم، و`9999px` للشارات الدائرية.

### ج. الحالات البصرية والانتقالات (Visual States & Transitions)

- **التحويم (`Hover`)**: انتقال سلس بمدة `120ms` عبر `AnimatedContainer` في `_UtilityIconButton`، `_LanguagePillOption`، `_SidebarNavTile`، `_UserAvatarChip`، وصفوف `_QuotationTableRow`.
- **الزر الأساسي وحالة التعطيل/التحميل (`_PrimaryButton`)**: يستخدم `AnimatedOpacity` (`120ms`) بشفافية `0.9` عند التحويم، و`0.5` عند التعطيل (`!enabled`) مع تغيير الخلفية إلى `palette.subtle`، ويعرض مؤشر تحميل دائري `CircularProgressIndicator` بقطر `16px` أثناء تنفيذ التأكيد.
- **تمييز الصفوف والتركيز**: الصف المحدد يأخذ لون `palette.info.withValues(alpha: 0.6)`، والصفوف المتناوبة تأخذ `palette.subtle.withValues(alpha: 0.5)` في جدول العروض و`0.4` في جدول البنود، بينما تأخذ حقول التواريخ والأزرار إطار تركيز بسمك `2px` بلون `palette.focusRing` (أو `palette.onDanger` عند خطأ التاريخ).
