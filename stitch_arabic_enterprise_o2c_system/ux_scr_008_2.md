# التوثيق التقني لشاشة الفواتير وإشعارات التسوية (`UX-SCR-008`)

> **المعرف:** `UX-SCR-008`  
> **اسم الشاشة:** الفواتير وإشعارات التسوية (Invoices & Adjustment Notes)  
> **المصدر البرمجي المرجعي:** `flutter/invoicing_notes_screen.dart`  
> **الوثيقة المرجعية المرتبطة:** `screens/invoicing-notes/InvoicingNotes.html`

---

## 1. هدف الشاشة (Screen Objective)

تهدف شاشة **الفواتير وإشعارات التسوية (`InvoicingNotesScreen`)** إلى إدارة دورة الفوترة التجارية والمحاسبية في نظام المبيعات والتدفق النقدي، مع تطبيق قواعد الحوكمة وفصل المهام (`Segregation of Duties - SoD`).

تتيح الشاشة للمستخدم:

- استعراض قائمة الفواتير (`InvoicesListTable`) ومتابعة حالتها المزدوجة: **الحالة التجارية** (`مسودة` / `مُرحّل تجاريًا`) و**الحالة المحاسبية** (`قيد الانتظار` / `قيد الترحيل المحاسبي` / `يتطلب تسوية`).
- الاطلاع على تفاصيل الفاتورة المختارة عبر ترويسة الحالة المزدوجة (`InvoiceDualStatusHeader`) والتبديل بين جدولي بنود الفاتورة (`InvoiceLinesTable`) والإشعارات الدائنة والمدينة (`AdjustmentNotesTable`).
- مراجعة ملخص المبالغ (المجموع الفرعي، إجمالي الضريبة، والإجمالي النهائي) في بطاقة الإجراءات الجانبية (`InvoiceStickySummaryCard`).
- اعتماد وترحيل مسودات الفواتير تجارياً مع منع منشئ الفاتورة تلقائياً من اعتمادها التزاماً بقاعدة فصل المهام، بالإضافة إلى إصدار إشعارات دائنة أو مدينة مرتبطة بالفاتورة.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على هيكل متجاوب ثنائي اللغة (`RTL` للعربية و`LTR` للإنجليزية)، مع نقطة توقف رئيسية عند `1024px` لتوزيع المحتوى السفلي إلى عمودين (`8:4`) على الشاشات الواسعة أو عمود واحد متراص على الشاشات الضيقة:

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── InvoicingTopUtilityBar (شريط علوي ثابت بارتفاع 56px)
        └── Expanded
            └── Row (crossAxisAlignment: stretch)
                ├── InvoicingNavigationSidebar (يظهر بعرض 250px عند _isSidebarOpen && width >= 1024)
                └── Expanded
                    └── SingleChildScrollView (padding: 24px)
                        └── Center → ConstrainedBox (maxWidth: 1440px)
                            └── Column (crossAxisAlignment: stretch)
                                ├── InvoicingPageHeader (العنوان + زر مسودة فاتورة جديدة)
                                ├── InvoicesListTable (جدول قائمة الفواتير)
                                ├── InvoiceDualStatusHeader (ترويسة الحالة التجارية والمحاسبية المزدوجة)
                                ├── InvoicingTabBar (تبويب تفاصيل الفاتورة / الإشعارات الدائنة والمدينة)
                                └── [تخطيط متجاوب حسب width >= 1024]
                                    ├── Row (flex 8 : flex 4) على الديسكتوب
                                    │   ├── InvoiceLinesTable أو AdjustmentNotesTable
                                    │   └── InvoiceStickySummaryCard
                                    └── Column على الشاشات الأصغر من 1024px
```

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. طبقة التصميم والنماذج (Tokens & Domain Models)

- **`InvoicingPalette`:** لوحة ألوان تدعم الوضع الفاتح (`InvoicingPalette.light`) والداكن (`InvoicingPalette.dark`) المتوافقة مع `WCAG 2.2 AA`.
- **`InvoicingSpacing` & `InvoicingRadii` & `InvoicingMotion`:** ثوابت المسافات (`4, 8, 12, 16, 24, 32`)، استدارة الحواف (`6px` للأزرار والبطاقات، `9999px` للشارات)، ومدد الانتقال الحركي (`100ms`, `180ms`, `150ms`).
- **`InvoicingTypography` & `formatInvoiceMoney`:** أنماط النصوص المعتمدة على `IBM Plex Sans Arabic` للنصوص و`IBM Plex Mono` للأرقام والمبالغ مع `tabularFigures()` وتنسيق عشري ديناميكي (`3` خانات لـ `YER` وخانتان لبقية العملات).
- **النماذج (`Models`):** `InvoicingLanguage`، `InvoiceCommercialStatus`، `InvoiceAccountingStatus`، `AdjustmentNoteType` (`creditNote, debitNote`)، `InvoicingTab` (`details, notes`)، `InvoicingScopeModel`، `InvoicingNavItemModel`، `InvoiceLineModel`، `AdjustmentNoteModel`، `InvoiceModel`، و`InvoicingNotesData`.

### ب. المكونات البنائية (Widgets)

1. **`InvoicingTopUtilityBar`:**
   - يضم زر القائمة الجانبية (`InvoicingIconButton`)، عنوان النظام، وشارة النطاق التشغيلي (`tenantId` و`companyId` عند `>= 900px`).
   - يضم `_LanguageTogglePill`، `InvoicingIconButton` لتبديل السمة، و`_UserProfileButton` (يعرض الاسم عند `>= 640px`).
2. **`InvoicingNavigationSidebar`:**
   - عمود تنقل بعرض `250px` يضم قسمي "النطاق التشغيلي الجاهز" (`ready`) و"العمليات التجارية" (`commerce`) عبر `_SidebarNavTile`.
3. **`InvoicingPageHeader`:**
   - تخطيط `Wrap` يعرض عنوان "الفواتير وإشعارات التسوية" وزر الإجراء الأساسي "مسودة فاتورة جديدة".
4. **`InvoicesListTable`:**
   - بطاقة جدول قابلة للتمرير أفقياً (`minWidth: 1020px`) بـ 6 أعمدة: رقم الفاتورة، رقم الأمر، الحالة التجارية (`InvoicingStatusBadge.commercial`)، الحالة المحاسبية (`InvoicingStatusBadge.accounting`)، الإجمالي، وتاريخ الإصدار.
5. **`InvoiceDualStatusHeader`:**
   - بطاقة ترويسة تعرض رقم الفاتورة، رقم أمر البيع المرتبط، اسم العميل، وشريحتي `_DualStatusChip` لعرض الحالتين التجارية والمحاسبية معاً.
6. **`InvoicingTabBar`:**
   - شريط تبويب يضم زرّي `_TabItemButton` ("تفاصيل الفاتورة" و"الإشعارات الدائنة والمدينة") مع خط سفلي `2px` بلون `palette.primary` للتبويب النشط.
7. **`InvoiceLinesTable` & `AdjustmentNotesTable`:**
   - **`InvoiceLinesTable`:** جدول بـ 5 أعمدة (`minWidth: 680px`): الصنف ورمز `SKU`، الكمية، سعر الوحدة، الضريبة، وإجمالي السطر.
   - **`AdjustmentNotesTable`:** جدول بـ 4 أعمدة (`minWidth: 680px`): رقم الإشعار، النوع (`InvoicingStatusBadge` بلون `info` للدائن و`warning` للمدين)، المبلغ، والسبب؛ ويعرض رسالة فارغة عند عدم وجود إشعارات.
8. **`InvoiceStickySummaryCard`:**
   - بطاقة ملخص وإجراءات تعرض `_SummaryMetricRow` للمجموع الفرعي وإجمالي الضريبة، والإجمالي النهائي بخط بارز (`RichText`)، متبوعة بثلاثة أزرار كاملة العرض (`fullWidth: true`):
     - `اعتماد وترحيل تجاري` (`InvoicingButtonVariant.primary` أو `disabledLocked` مع تنبيه قاعدة فصل المهام عند `isCreatorCurrentUser`).
     - `إصدار إشعار دائن` (`InvoicingButtonVariant.secondary`).
     - `إصدار إشعار مدين` (`InvoicingButtonVariant.secondary`).

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تدير `InvoicingNotesScreen` الحالة محلياً وتستجيب لتفاعلات المستخدم وفق السيناريوهات التالية:

| الأداة / التفاعل | متغير الحالة المتأثر | السلوك والاستجابة |
| :--- | :--- | :--- |
| **تبديل اللغة (`_LanguageTogglePill`)** | `_language` (`ar` / `en`) | يقلب اتجاه الشاشة فوراً (`RTL` / `LTR`) ويحدّث جميع النصوص، التبويبات، أسماء العملاء، والشارات. |
| **تبديل السمة (`InvoicingIconButton`)** | `_isDarkMode` (`bool`) | يبدّل الألوان بين `InvoicingPalette.light` و`InvoicingPalette.dark`. |
| **اختيار صف في `InvoicesListTable`** | `_selectedIndex` (`int`) | يميز الصف المختار بلون `palette.info.withValues(alpha: 0.6)` ويحدّث `InvoiceDualStatusHeader` والجدول النشط و`InvoiceStickySummaryCard` فوراً. |
| **تبديل التبويب (`InvoicingTabBar`)** | `_activeTab` (`InvoicingTab`) | يبدّل العرض بين `InvoiceLinesTable` (`details`) و`AdjustmentNotesTable` (`notes`). |
| **زر اعتماد وترحيل تجاري (`InvoiceStickySummaryCard`)** | `_isPosting`، `_invoices[_selectedIndex]` | يكون الزر مقفلاً (`disabledLocked` مع أيقونة قفل وتنبيه أصفر) إذا كان المستخدم هو منشئ الفاتورة (`isCreatorCurrentUser`) أو إذا لم تكن مسودة. عند التفعيل يدخل في حالة تحميل `500ms` ثم يحدّث الحالة التجارية إلى `commerciallyPosted` والمحاسبية إلى `accountingPostingInProgress` ويعرض `SnackBar`. |
| **إصدار إشعار دائن / مدين (`InvoiceStickySummaryCard`)** | `_invoices[_selectedIndex].notes`، `_activeTab` | ينشئ إشعاراً جديداً برقم تسلسلي تلقائي (`CN-` أو `DN-`)، يضيفه إلى قائمة إشعارات الفاتورة، ينقل المستخدم تلقائياً إلى تبويب `الإشعارات الدائنة والمدينة`، ويعرض `SnackBar` تأكيدي. |
| **زر مسودة فاتورة جديدة (`InvoicingPageHeader`)** | — | يستدعي `onNewDraftTap` إن وُجد، أو يعرض `SnackBar` إعلامي بفتح نموذج مسودة جديدة. |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`InvoicingPalette`)

يعتمد التصميم على أسطح مسطحة بالكامل (`Flat Surfaces`) وحدود `1px` بدون أي تدرجات لونية:

- **الوضع الفاتح (`Light`):** خلفية لوحة العمل `#F6F8FA`، أسطح البطاقات `#FFFFFF`، السطح الثانوي `#EEF2F6`، الحدود `#D0D7DE`، النص الأساسي `#1F2328`، اللون الأساسي `#0969DA`، النجاح `#116329` على `#DAFBE1`، التحذير `#7D4E00` على `#FFF8C5`، والخطر `#A40E26` على `#FFEBE9`.
- **الوضع الداكن (`Dark`):** خلفية لوحة العمل `#0D1117`، أسطح البطاقات `#161B22`، السطح الثانوي `#1F2630`، الحدود `#30363D`، النص الأساسي `#F0F6FC`، اللون الأساسي `#4493F8`، مع درجات دلالية متوافقة مع `WCAG 2.2 AA`.

### ب. الخطوط وتنسيق البيانات (`InvoicingTypography`)

- **النصوص:** خط `IBM Plex Sans Arabic` بمقاسات متدرجة (`24px` للعنوان الرئيسي، `18px` للعناوين الفرعية، `14px` للمتن، `13px` للتسميات، و`12px` للنصوص الثانوية والشارات).
- **الأرقام والمبالغ المالية:** خط `IBM Plex Mono` مع `FontFeature.tabularFigures()` لأرقام الفواتير وأوامر البيع والإشعارات ورموز `SKU` والمبالغ المالية.

### ج. المسافات والاستدارة (`InvoicingSpacing` & `InvoicingRadii`)

- **المسافات:** مضاعفات `4px` (`4, 8, 12, 16, 24, 32`)؛ حشوة المحتوى الرئيسي وبطاقة الملخص `24px`، والفراغات بين الأقسام الرئيسية `16px`.
- **الاستدارة:** `6px` لعناصر التحكم والبطاقات والجداول وشرائح الحالة، و`9999px` لشارات الحالة ومبدّل اللغة.

### د. الحركات والانتقالات (`InvoicingMotion`)

- **تبديل الحالات (`stateChange`):** `100ms` مع منحنى `Curves.easeOut` في `AnimatedContainer` لأزرار التبويب (`_TabItemButton`)، أزرار الإجراءات (`InvoicingActionButton`)، مبدّل اللغة، وعناصر القائمة الجانبية.
- **ظهور واختفاء الأسطح (`surfaceEnter` / `surfaceExit`):** `180ms` للدخول و`150ms` للخروج مع `Curves.easeOut`.
- **محاكاة الترحيل التجاري:** مهلة `500ms` مع عرض `CircularProgressIndicator` بسمك `2px` داخل زر الاعتماد والترحيل.
