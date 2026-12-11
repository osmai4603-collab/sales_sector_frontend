# التوثيق التقني لشاشة تسجيل التسليمات (`UX-SCR-007 — DeliveryRecording`)

**ملف التنفيذ المصدري (Flutter/Dart):** `flutter/delivery_recording_screen.dart`  
**الشاشة المرجعية (HTML):** `screens/delivery-recording/DeliveryRecording.html`

---

## 1. هدف الشاشة (Screen Objective)

تُمكّن شاشة **تسجيل التسليمات** مسؤولي المخازن والعمليات اللوجستية من تسجيل عمليات تسليم البضائع الجزئية أو الكاملة المرتبطة بأمر بيع مؤكد (`ConfirmedOrderDeliveryContext`). تعرض الشاشة سجل التسليمات السابقة المقفلة (`DeliveriesHistoryTable`)، وتتيح تحديد تاريخ التسليم، وإدخال الكمية المُسلّمة حالياً لكل بند مع التحقق اللحظي من عدم تجاوز الكمية المتبقية (`remainingQty`)، ثم تأكيد التسليم عبر نافذة حوارية تحذيرية (`DeliveryConfirmationDialog`) تشدد على أن سجل التسليم نهائي وغير قابل للتعديل أو الحذف بعد الحفظ.

---

## 2. التخطيط العام (Layout Architecture)

تُبنى الشاشة داخل `Directionality` (يتبدّل بين `TextDirection.rtl` للعربية و`TextDirection.ltr` للإنجليزية) و`Scaffold` بخلفية `palette.canvas`، وتتكون بنيتها من الطبقات الآتية:

1. **الشريط العلوي الثابت (`DeliveryTopUtilityBar`)**:
   - يمتد بعرض الشاشة بارتفاع `56px` في أعلى `Column` الرئيسي.
2. **منطقة العمل الوسطى (`Expanded` -> `Row`)**:
   - **القائمة الجانبية (`DeliveryNavigationSidebar`)**: تظهر بعرض `250px` عندما يكون عرض الشاشة `>= 1024px` وتكون حالة `_isSidebarOpen == true`.
   - **مساحة المحتوى القابلة للتمرير (`Expanded` -> `SingleChildScrollView` -> `Center` -> `ConstrainedBox(maxWidth: 1440)`)**: تضم `Column` بمسافة داخلية `24px` (`DeliverySpacing.xl`) يحتوي بالتسلسل على:
     1. عنوان الصفحة الرئيسي («تسجيل التسليمات»).
     2. جدول سجل التسليمات السابقة (`DeliveriesHistoryTable`).
     3. بطاقة سياق أمر البيع المؤكد وتاريخ التسليم (`OrderDeliveryContextHeader`).
     4. شريط تحذير عدم قابلية التعديل (`DeliveryImmutabilityBanner`).
     5. شبكة إدخال كميات بنود التسليم (`DeliveryLinesGrid`).
     6. زر «تسجيل التسليم» (`DeliveryActionButton`) بمحاذاة نهاية السطر (`AlignmentDirectional.centerEnd`).
3. **الطبقة الحوارية (`showDialog`)**:
   - تفتح نافذة `DeliveryConfirmationDialog` في منتصف الشاشة فوق طبقة تعتيم عند تأكيد التسليم.

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Domain Models)

تُحقن البيانات في `DeliveryRecordingScreen` عبر `DeliveryRecordingData`:

- **`DeliveryScopeModel`**: بيانات المستأجر (`tenantId`)، الشركة (`companyId`)، اسم المستخدم، والحرف الأول (`userInitial`).
- **`DeliveryNavItemModel`**: عناصر التنقل الجانبي المصنفة إلى `ready` و`commerce` مع خصائص `isActive` و`isDisabled`.
- **`DeliveryHistoryModel`**: سجل تسليم سابق (`deliveryNumber`, `orderNumber`, `deliveryDate`, `lineCount`, و`status` من نوع `DeliveryRecordStatus.recordedFinal`).
- **`DeliveryLineInputModel`**: بند تسليم تفاعلي (`sku`, `nameAr`, `nameEn`, `orderedQty`, `previouslyDeliveredQty`, `deliverNowQty`) مع خصائص محسوبة (`remainingQty = orderedQty - previouslyDeliveredQty` و`isValid = deliverNowQty >= 0 && deliverNowQty <= remainingQty`) ودالة `copyWith`.
- **`ConfirmedOrderDeliveryContext`**: سياق الأمر المؤكد (`orderNumber`, `customerNameAr/En`, `deliveryDate`, وقائمة `lines`) مع خصائص محسوبة (`allLinesValid`, `hasAnyQuantityToDeliver`, `canSubmit`).

### ب. شجرة الودجات المستقلة (Widget Tree)

| اسم الودجت | النوع | الوظيفة ومكان التوضع |
| :--- | :--- | :--- |
| `DeliveryRecordingScreen` | `StatefulWidget` | الودجت الجذر لإدارة الثيم، اللغة، القائمة الجانبية، سجل التسليمات (`_deliveries`)، سياق الأمر (`_activeOrder`)، وحالة التحميل (`_isSubmitting`). |
| `DeliveryTopUtilityBar` | `StatelessWidget` | الشريط العلوي؛ يضم `DeliveryIconButton`، العنوان، شارة النطاق (عند عرض `>= 900px`)، `_LanguageTogglePill`، و`_UserProfileButton`. |
| `DeliveryNavigationSidebar` | `StatelessWidget` | القائمة الجانبية المقسمة عبر `_SidebarNavTile` بين النطاق التشغيلي والعمليات التجارية. |
| `DeliveriesHistoryTable` | `StatelessWidget` | جدول بـ 5 أعمدة يعرض التسليمات المسجلة مع شارة `DeliveryStatusBadge` («مُسجّل (نهائي)»). |
| `OrderDeliveryContextHeader` | `StatelessWidget` | بطاقة ثلاثية الأعمدة (`>= 768px`) أو متراصة (`< 768px`) تعرض رقم الأمر المؤكد مع شارة الحالة، اسم العميل، وحقل تاريخ التسليم (`TextField`). |
| `DeliveryImmutabilityBanner` | `StatelessWidget` | شريط تحذير أصفر ينبّه المستخدم إلى عدم إمكانية تعديل أو حذف سجل التسليم بعد الحفظ. |
| `DeliveryLinesGrid` | `StatelessWidget` | جدول تفاعلي بـ 5 أعمدة (`الصنف`, `الكمية المطلوبة`, `المُسلّم سابقًا`, `المتبقي`, `الكمية المُسلّمة الآن`) يحتوي على `DeliveryQuantityInput` في العمود الأخير. |
| `DeliveryQuantityInput` | `StatefulWidget` | حقل إدخال رقمي مخصص (`digitsOnly` بعرض `100px`) يتحقق من صحة الكمية المدخلة ويلون الخلفية والحدود عند الخطأ. |
| `DeliveryConfirmationDialog` | `StatelessWidget` | نافذة تأكيد بحد أقصى للعرض `440px` للتنبيه النهائي قبل تسجيل التسليم. |
| `DeliveryActionButton` | `StatefulWidget` | زر إجراءات يدعم النمطين `primary` و`secondary` مع حالات التحويم والضغط والتركيز والتعطيل والتحميل. |

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

1. **الشريط العلوي والقائمة الجانبية**:
   - يبدّل زر القائمة `_isSidebarOpen` لإظهار/إخفاء القائمة الجانبية على شاشات سطح المكتب (`>= 1024px`).
   - يبدّل `_LanguageTogglePill` اللغة واتجاه الواجهة (`RTL`/`LTR`) فوراً.
   - العناصر المقفلة (`isDisabled == true`) مثل الفواتير والمدفوعات والمرتجعات معطلة النقر مع مؤشر `SystemMouseCursors.forbidden`.

2. **حقل الكمية المُسلّمة الآن (`DeliveryQuantityInput`)**:
   - يقيّد الإدخال بالأرقام الصحيحة فقط عبر `FilteringTextInputFormatter.digitsOnly` مع محاذاة لليمين واتجاه `TextDirection.ltr`.
   - كل تغيير في النص يستدعي `_updateLineQuantity` لتحديث `deliverNowQty` في البند وإعادة تقييم `line.isValid` و`_activeOrder.canSubmit`.
   - إذا أدخل المستخدم كمية أكبر من `remainingQty`، يتحول `isValid` إلى `false`، فتتبدل خلفية الحقل إلى `palette.danger` وحدوده إلى `palette.onDanger`، ويتعطل زر «تسجيل التسليم» فوراً.
   - عند نجاح الحفظ (`didUpdateWidget`)، يتحدث نص الحقل تلقائياً إلى `0` بعد ترحيل الكميات.

3. **تأكيد وحفظ التسليم (`_openConfirmationModal`)**:
   - لا يفتح الحوار إلا إذا كانت جميع السطور صالحة (`allLinesValid`) وُجدت كمية واحدة على الأقل أكبر من صفر (`hasAnyQuantityToDeliver`).
   - بعد تأكيد المستخدم في `DeliveryConfirmationDialog`، يدخل زر «تسجيل التسليم» حالة التحميل (`_isSubmitting = true`) لمدة `500ms`.
   - عند الاكتمال: يُضاف سجل جديد إلى أعلى `_deliveries`، وتُجمع الكميات المُسلّمة مع `previouslyDeliveredQty` وتُصفّر `deliverNowQty` في جميع السطور، ثم يُستدعى `onDeliveryRecorded` ويُعرض `SnackBar` عائم.

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`DeliveryPalette` — WCAG 2.2 AA)

تعتمد الشاشة أسطحاً مسطحة بحدود `1px` بدون تدرجات لونية زخرفية:

| الدور اللوني | الوضع الفاتح (`light`) | الوضع الداكن (`dark`) | الاستخدام |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة الرئيسية |
| `surface` | `#FFFFFF` | `#161B22` | الجداول، البطاقات، الشريط العلوي، والحوار |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص والعناوين الرئيسية |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | التسميات الفرعية والكميات المُسلّمة سابقاً |
| `subtle` | `#EEF2F6` | `#1F2630` | رؤوس الجداول، الصفوف المتناوبة (`0.4 alpha`)، وحالات التحويم |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والجداول |
| `borderControl` | `#858E98` | `#6E7681` | حدود الأزرار وحقول الإدخال |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | زر «تسجيل التسليم» وزر التأكيد |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز بسمك `2px` |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | عنصر القائمة النشط وأفاتار المستخدم |
| `success` / `onSuccess` | `#DAFBE1` / `#116329` | `#122B1A` / `#56D364` | شارات «مُسجّل (نهائي)» و«مؤكد» |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2B210B` / `#E3B341` | شريط تحذير عدم القابلية للتعديل وأيقونة الحوار |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | حالة خطأ تجاوز الكمية المتبقية في `DeliveryQuantityInput` |

### ب. الخطوط والمسافات والانحناءات (`DeliveryTypography`, `DeliverySpacing`, `DeliveryRadii`)

- **الخطوط**:
  - `IBM Plex Sans Arabic` للنصوص العامة (`display: 24px`, `heading: 18px`, `body: 14px`, `label: 13px`, `caption: 12px`).
  - `IBM Plex Mono` لأرقام التسليمات والأوامر والكميات والتواريخ (`numeric` مع `FontFeature.tabularFigures()` وفرض `TextDirection.ltr`).
- **المسافات والانحناءات**: سلم مسافات موحد (`4, 8, 12, 16, 24, 32`)، وانحناء `6px` للبطاقات وعناصر التحكم، و`9999px` للشارات الدائرية.

### ج. الحالات البصرية والانتقالات (`DeliveryMotion`)

- **الانتقالات الزمنية**: تستخدم `DeliveryMotion.stateChange` (`100ms`, `Curves.easeOut`) عبر `AnimatedContainer` في `DeliveryActionButton` و`DeliveryIconButton` و`_LanguageOption` و`_UserProfileButton` و`_SidebarNavTile`.
- **تفاعل الأزرار وحقل الكمية**:
  - تتغير شفافية الزر الأساسي إلى `0.9` عند التحويم، و`0.82` عند الضغط، و`0.5` عند التعطيل، مع عرض `CircularProgressIndicator` بقطر `16px` أثناء الحفظ.
  - يتحول إطار حقل `DeliveryQuantityInput` وحقل التاريخ إلى سمك `2px` بلون `palette.focusRing` عند التركيز، أو بلون `palette.onDanger` مع خلفية `palette.danger` عند إدخال كمية غير صالحة.
