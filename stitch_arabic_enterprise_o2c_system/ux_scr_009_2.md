# التوثيق التقني لشاشة المدفوعات والتخصيص والاسترداد (`UX-SCR-009`)

> **المعرف:** `UX-SCR-009`  
> **اسم الشاشة:** المدفوعات والتخصيص والاسترداد (Payments, Allocation & Refunds)  
> **المصدر البرمجي المرجعي:** `flutter/payments_allocation_screen.dart`  
> **الوثيقة المرجعية المرتبطة:** `screens/payments-allocation/PaymentsAllocation.html`

---

## 1. هدف الشاشة (Screen Objective)

تهدف شاشة **المدفوعات والتخصيص والاسترداد (`PaymentsAllocationScreen`)** إلى إدارة دورة التحصيل والتسوية النقدية في نظام المبيعات والتدفق النقدي، بدءاً من استلام الدفعات والمقدمات المالية، مروراً بتخصيصها على الفواتير المفتوحة، وانتهاءً بإصدار عمليات الاسترداد للأرصدة غير المخصصة.

تتيح الشاشة للمستخدم:

- استعراض سجل المدفوعات والمقدمات المالية (`PaymentsListTable`) مع متابعة المبلغ الإجمالي والرصيد غير المخصص لكل مرجع.
- التبديل بين ثلاث مساحات عمل متخصصة عبر شريط التبويبات (`PaymentsWorkspaceTabBar`):
  1. **تسجيل دفعة / مقدمة (`recordPayment`):** إنشاء دفعة عادية أو دفعة مقدمة لعميل محدد وإضافتها فوراً إلى السجل.
  2. **تخصيص على الفواتير (`allocateInvoices`):** توزيع الرصيد المتاح للدفعة المختارة على الفواتير المرحّلة المفتوحة مع التحقق الفوري من عدم تجاوز الرصيد المتاح أو الرصيد المفتوح لكل فاتورة.
  3. **إصدار استرداد (`issueRefund`):** رد مبلغ من الرصيد غير المخصص للدفعة المختارة مع توثيق سبب الاسترداد.

---

## 2. التخطيط العام (Layout Architecture)

تعتمد الشاشة على هيكل متجاوب ثنائي اللغة (`RTL` للعربية و`LTR` للإنجليزية)، مع نقطة توقف رئيسية للعمود الجانبي عند `1024px`:

```text
Directionality (RTL / LTR)
└── Scaffold (backgroundColor: palette.canvas)
    └── Column
        ├── PaymentsTopUtilityBar (شريط علوي ثابت بارتفاع 56px)
        └── Expanded
            └── Row (crossAxisAlignment: stretch)
                ├── PaymentsNavigationSidebar (يظهر بعرض 250px عند _isSidebarOpen && width >= 1024)
                └── Expanded
                    └── SingleChildScrollView (padding: 24px)
                        └── Center → ConstrainedBox (maxWidth: 1440px)
                            └── Column (crossAxisAlignment: stretch)
                                ├── Text (عنوان الصفحة: المدفوعات والتخصيص والاسترداد)
                                ├── PaymentsListTable (جدول سجل المدفوعات والمقدمات)
                                ├── PaymentsWorkspaceTabBar (شريط التبويبات الثلاثي)
                                └── [أحد ألواح العمل حسب _activeTab]
                                    ├── RecordPaymentTabPanel
                                    ├── AllocateInvoicesTabPanel
                                    └── IssueRefundTabPanel
```

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. طبقة التصميم والنماذج (Tokens & Domain Models)

- **`PaymentsPalette`:** لوحة ألوان تدعم الوضع الفاتح (`PaymentsPalette.light`) والداكن (`PaymentsPalette.dark`) المتوافقة مع `WCAG 2.2 AA`.
- **`PaymentsSpacing` & `PaymentsRadii` & `PaymentsMotion`:** ثوابت المسافات (`4, 8, 12, 16, 24, 32`)، استدارة الحواف (`6px` للأزرار والبطاقات، `9999px` للشارات)، ومدد الانتقال الحركي (`100ms`, `180ms`, `150ms`).
- **`PaymentsTypography` & `formatPaymentMoney`:** أنماط النصوص المعتمدة على `IBM Plex Sans Arabic` للنصوص و`IBM Plex Mono` للأرقام والمبالغ المالية مع `tabularFigures()` وتنسيق عشري ديناميكي (`3` خانات لعملة `YER` وخانتان لبقية العملات).
- **النماذج (`Models`):** `PaymentsLanguage`، `PaymentType` (`payment, advance`)، `PaymentsWorkspaceTab` (`recordPayment, allocateInvoices, issueRefund`)، `PaymentsScopeModel`، `PaymentsNavItemModel`، `PaymentRecordModel`، `OpenInvoiceAllocationModel`، و`PaymentsAllocationData`.

### ب. المكونات البنائية (Widgets)

1. **`PaymentsTopUtilityBar`:**
   - يضم زر طي/توسيع القائمة الجانبية (`PaymentsIconButton`)، عنوان النظام، وشارة النطاق التشغيلي (`tenantId` و`companyId` عند `>= 900px`).
   - يضم في الجهة المقابلة: `_LanguageTogglePill` لتبديل اللغة، `PaymentsIconButton` لتبديل السمة الفاتحة/الداكنة، و`_UserProfileButton` (يعرض الاسم عند `>= 640px`).
2. **`PaymentsNavigationSidebar`:**
   - عمود تنقل بعرض `250px` مقسم إلى قسمي "النطاق التشغيلي الجاهز" (`ready`) و"العمليات التجارية" (`commerce`) عبر عناصر `_SidebarNavTile`.
3. **`PaymentsListTable`:**
   - بطاقة جدول قابلة للتمرير أفقياً (`minWidth: 1020px`) بـ 6 أعمدة: مرجع الدفعة، العميل، النوع (`PaymentTypeBadge`)، المبلغ، الرصيد غير المخصص، وتاريخ الاستلام.
   - يستخدم `_ClickableCell` لاختيار الدفعة النشطة وتمييز صفها بلون `palette.info.withValues(alpha: 0.6)`.
4. **`PaymentsWorkspaceTabBar`:**
   - شريط تبويبات أفقي قابل للتمرير يحتوي على 3 أزرار (`_TabButton`) مع مؤشر سفلي بسمك `2px` بلون `palette.primary` للتبويب النشط.
5. **`RecordPaymentTabPanel`:**
   - نموذج متجاوب (3 أعمدة أفقية عند `>= 768px` أو عمودي دون ذلك) يضم قائمة اختيار العميل (`DropdownButtonFormField<int>`)، قائمة نوع العملية (`DropdownButtonFormField<PaymentType>`)، حقل المبلغ (`TextField`)، وزر `تسجيل الدفعة`.
6. **`AllocateInvoicesTabPanel`:**
   - يتكون من 3 أقسام:
     - **`_PaymentSummaryHeader`:** شبكة متجاوبة (4/2/1 أعمدة) تعرض مرجع الدفعة، المبلغ الكلي، العملة، والرصيد المتاح للتخصيص.
     - **جدول الفواتير المفتوحة (`Table` بعرض أدنى `880px`):** يعرض رقم الفاتورة، الحالة (`InvoicePostedBadge`)، الرصيد المفتوح، وحقل إدخال التخصيص (`AllocationAmountInput`).
     - **تذييل التحقق والإجراءات:** يعرض `إجمالي المخصّص الآن` والحد الأقصى المتاح، مع زرّي `إلغاء` و`تأكيد التخصيص`.
7. **`IssueRefundTabPanel`:**
   - نموذج متجاوب (عمودان عند `>= 768px` أو عمودي دون ذلك) يضم حقل مبلغ الاسترداد (مع عرض الحد الأقصى المتاح)، حقل سبب الاسترداد، وزر `تأكيد الاسترداد`.

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

تدير `PaymentsAllocationScreen` الحالة محلياً وتستجيب لتفاعلات المستخدم وفق السيناريوهات التالية:

| الأداة / التفاعل | متغير الحالة المتأثر | السلوك والاستجابة |
| :--- | :--- | :--- |
| **تبديل اللغة (`_LanguageTogglePill`)** | `_language` (`ar` / `en`) | يقلب اتجاه الشاشة فوراً (`RTL` / `LTR`) ويحدّث جميع النصوص، التبويبات، أسماء العملاء، والشارات. |
| **تبديل السمة (`PaymentsIconButton`)** | `_isDarkMode` (`bool`) | يبدّل الألوان بين `PaymentsPalette.light` و`PaymentsPalette.dark`. |
| **اختيار صف في `PaymentsListTable`** | `_selectedPaymentIndex` (`int`) | يحدّث الصف المميز في الجدول، ويعيد ربط `_PaymentSummaryHeader` وحسابات التخصيص والاسترداد بالدفعة المختارة. |
| **التنقل بين التبويبات (`PaymentsWorkspaceTabBar`)** | `_activeTab` (`PaymentsWorkspaceTab`) | يعرض اللوح المطابق للتبويب المختار (`RecordPaymentTabPanel` أو `AllocateInvoicesTabPanel` أو `IssueRefundTabPanel`). |
| **إرسال نموذج تسجيل دفعة (`RecordPaymentTabPanel`)** | `_payments`، `_selectedPaymentIndex`، `_activeTab` | ينشئ سجل دفعة أو مقدمة جديداً، يدرجه في بداية القائمة، يحدده تلقائياً، وينقل المستخدم مباشرة إلى تبويب `تخصيص على الفواتير` مع عرض `SnackBar`. |
| **تعديل مبالغ التخصيص (`AllocationAmountInput`)** | `_openInvoices`، `_totalAllocatedNow`، `_isAllocationValid` | يتحقق لحظياً من أن كل مبلغ لا يتجاوز الرصيد المفتوح للفاتورة وأن المجموع الكلي لا يتجاوز الرصيد غير المخصص للدفعة؛ عند التجاوز يتحول الحقل ونص التذييل إلى لون الخطر (`palette.onDanger` / `palette.danger`) ويتعطل زر التأكيد. |
| **زر تأكيد التخصيص وإلغاء (`AllocateInvoicesTabPanel`)** | `_isConfirmingAllocation`، `_payments`، `_openInvoices` | عند التأكيد يدخل الزر في حالة تحميل لمدة `500ms`، ثم يخصم المبلغ من `unallocatedBalance` ومن `openBalance` للفواتير ويصفر حقول الإدخال مع عرض `SnackBar`. زر الإلغاء يصفر حقول التخصيص فوراً. |
| **إصدار استرداد (`IssueRefundTabPanel`)** | `_payments[_selectedPaymentIndex]` | يتحقق من أن المبلغ المدخل أكبر من صفر ولا يتجاوز `unallocatedBalance`؛ وإلا يعرض `SnackBar` تنبيهي. عند النجاح يخصم المبلغ من الرصيد غير المخصص. |

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`PaymentsPalette`)

يعتمد التصميم على أسطح مسطحة بالكامل (`Flat Surfaces`) وحدود `1px` بدون أي تدرجات لونية:

- **الوضع الفاتح (`Light`):** خلفية لوحة العمل `#F6F8FA`، أسطح البطاقات `#FFFFFF`، السطح الثانوي `#EEF2F6`، الحدود `#D0D7DE`، النص الأساسي `#1F2328`، اللون الأساسي `#0969DA`، النجاح `#116329` على `#DAFBE1`، التحذير `#7D4E00` على `#FFF8C5`، والخطر `#A40E26` على `#FFEBE9`.
- **الوضع الداكن (`Dark`):** خلفية لوحة العمل `#0D1117`، أسطح البطاقات `#161B22`، السطح الثانوي `#1F2630`، الحدود `#30363D`، النص الأساسي `#F0F6FC`، اللون الأساسي `#4493F8`، مع درجات دلالية متوافقة مع `WCAG 2.2 AA`.

### ب. الخطوط وتنسيق البيانات (`PaymentsTypography`)

- **النصوص:** خط `IBM Plex Sans Arabic` بأوزان `400/500/600` ومقاسات `24px` للعنوان الرئيسي، `18px` للعناوين الفرعية، `14px` للمتن، `13px` للتسميات، و`12px` للنصوص الثانوية.
- **الأرقام والمبالغ المالية:** خط `IBM Plex Mono` مع `FontFeature.tabularFigures()` لمحاذاة المبالغ المالية وأرقام الفواتير والمراجع بدقة.

### ج. المسافات والاستدارة (`PaymentsSpacing` & `PaymentsRadii`)

- **المسافات:** مضاعفات `4px` (`4, 8, 12, 16, 24, 32`)؛ حشوة المحتوى الرئيسي والنماذج `24px`، والفراغات بين الأقسام `16px`.
- **الاستدارة:** `6px` لعناصر التحكم وحقول الإدخال والبطاقات والجداول، و`9999px` لشارات النوع والحالة ومبدّل اللغة.

### د. الحركات والانتقالات (`PaymentsMotion`)

- **تبديل الحالات (`stateChange`):** `100ms` مع منحنى `Curves.easeOut` في `AnimatedContainer` لأزرار التبويبات (`_TabButton`)، أزرار الإجراءات (`PaymentsActionButton`)، مبدّل اللغة، وعناصر القائمة الجانبية.
- **ظهور واختفاء الأسطح (`surfaceEnter` / `surfaceExit`):** `180ms` للدخول و`150ms` للخروج مع `Curves.easeOut`.
- **محاكاة تأكيد التخصيص:** مهلة `500ms` مع عرض `CircularProgressIndicator` بسمك `2px` داخل زر التأكيد.
