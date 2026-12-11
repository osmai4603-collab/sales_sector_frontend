# التوثيق التقني لشاشة أوامر البيع والاعتمادات (`UX-SCR-006 — SalesOrdersWorkspace`)

**ملف التنفيذ المصدري (Flutter/Dart):** `flutter/sales_orders_workspace_screen.dart`  
**الشاشة المرجعية (HTML):** `screens/sales-orders-workspace/SalesOrdersWorkspace.html`

---

## 1. هدف الشاشة (Screen Objective)

تُعد شاشة **أوامر البيع والاعتمادات** مركز التحكم التشغيلي لإدارة دورة حياة أوامر البيع بعد تحويلها من عروض الأسعار. تتيح الشاشة استعراض قائمة أوامر البيع مع الترقيم، وفحص الأبعاد الأربعة لحالة كل أمر (**حالة الأمر**، **حالة التسليم**، **حالة الفوترة**، **حالة الدفع**)، ومراجعة بنود الأمر وسجل الاعتمادات المطلوبة مع تطبيق سياسة **فصل المهام (`SoD — Segregation of Duties`)** التي تمنع منشئ الطلب من اعتماده. كما تنبّه الشاشة عند وجود حظر ائتماني (`409 credit_blocked`) وتوفّر إجراءات تأكيد الأمر وتثبيت لقطة الأسعار أو إلغائه نهائياً عبر نافذة تأكيد تحذيرية.

---

## 2. التخطيط العام (Layout Architecture)

تُبنى الشاشة داخل `Directionality` (يتبدّل بين `TextDirection.rtl` للعربية و`TextDirection.ltr` للإنجليزية) و`Scaffold` بخلفية `palette.canvas`، وتتوزع بنيتها على النحو الآتي:

1. **الشريط العلوي الثابت (`SalesOrdersTopUtilityBar`)**:
   - يثبت في أعلى `Column` الرئيسي بارتفاع `56px`.
2. **منطقة العمل الوسطى (`Expanded` -> `Row`)**:
   - **القائمة الجانبية (`SalesOrdersNavigationSidebar`)**: تظهر بعرض `250px` على الشاشات العريضة (`>= 1024px`) عند تفعيل `_isSidebarOpen`.
   - **محتوى العمل القابل للتمرير (`Expanded` -> `SingleChildScrollView` -> `Center` -> `ConstrainedBox(maxWidth: 1440)`)**: يضم `Column` بمسافة داخلية `24px` (`SalesOrdersSpacing.xl`) يحتوي بالتسلسل على:
     1. رأس الصفحة (`SalesOrdersPageHeader`).
     2. جدول أوامر البيع والترقيم (`SalesOrdersListTable`).
     3. شريط الحالات رباعي الأبعاد (`OrderFourDimensionStatusStrip`).
     4. شريط تحذير الحظر الائتماني (`CreditBlockedAlertBanner`) ويظهر شرطياً عند `_selectedOrder.isCreditBlocked == true`.
     5. **منطقة تفاصيل الأمر المحدد (`isDesktop >= 1024px`)**:
        - **في سطح المكتب**: `Row` بنسبة `8:4` يضم في عموده الرئيسي جدول البنود (`OrderLinesTable`) وسجل الاعتمادات (`OrderApprovalsPanel`)، وفي عموده الجانبي بطاقة الملخص والإجراءات (`OrderStickySummaryCard`).
        - **في الشاشات الأصغر**: `Column` متراص يعرض البنود ثم الاعتمادات ثم بطاقة الملخص.
3. **الطبقة الحوارية (`showDialog`)**:
   - تفتح نافذة `CancelOrderConfirmationDialog` فوق طبقة تعتيم عند الضغط على «إلغاء الأمر».

---

## 3. المكونات الداخلية (Component Breakdown)

### أ. نماذج البيانات المحقونة (Domain Models)

تُحقن البيانات في `SalesOrdersWorkspaceScreen` عبر `SalesOrdersWorkspaceData`:

- **`SalesOrdersScopeModel`**: بيانات المستأجر (`tenantId`)، الشركة (`companyId`)، واسم المستخدم والحرف الأول (`userInitial`).
- **`SalesOrdersNavItemModel`**: عناصر التنقل المصنفة إلى `ready` و`commerce` مع خصائص `isActive` و`isDisabled`.
- **`SalesOrderLineModel`**: بنود أمر البيع (`sku`, `nameAr`, `nameEn`, `quantity`, `unitPrice`, `taxAmount`, `lineTotal`, `currency`).
- **`SalesOrderApprovalModel`**: سجل طلب اعتماد (`id`, `type` من `ApprovalType.discount | credit`, `titleAr/En`, `requesterAr/En`, `requestedDate`, `status` من `ApprovalStatus.pending | blockedBySoD | approved`, و`isCurrentUserRequester`).
- **`SalesOrderModel`**: السجل الكامل للأمر متضمناً الأبعاد الأربعة (`OrderStatus`, `DeliveryStatus`, `InvoicingStatus`, `PaymentStatus`)، السياسات المالية، مؤشر الحظر الائتماني `isCreditBlocked`، وخصائص محسوبة (`hasSoDBlock`, `canConfirm`, `canCancel`) ودالة `copyWith`.

### ب. شجرة الودجات المستقلة (Widget Tree)

| اسم الودجت | النوع | الوظيفة ومكان التوضع |
| :--- | :--- | :--- |
| `SalesOrdersWorkspaceScreen` | `StatefulWidget` | الودجت الجذر لإدارة الثيم، اللغة، القائمة الجانبية، الأمر المحدد (`_selectedIndex`)، الترقيم (`_currentPage`)، وحالات التحميل للتأكيد والإلغاء. |
| `SalesOrdersTopUtilityBar` | `StatelessWidget` | الشريط العلوي؛ يحتوي على `SalesOrdersIconButton`، العنوان، شارة النطاق (تظهر عند عرض `>= 900px`)، `_LanguageTogglePill`، و`_UserProfileButton`. |
| `SalesOrdersNavigationSidebar` | `StatelessWidget` | القائمة الجانبية المقسمة عبر `_SidebarSectionHeader` و`_SidebarNavTile` بين النطاق التشغيلي والعمليات التجارية. |
| `SalesOrdersPageHeader` | `StatelessWidget` | رأس الصفحة باستخدام `Wrap`؛ يعرض العنوان وزر `SalesOrdersActionButton` («أمر بيع جديد»). |
| `SalesOrdersListTable` | `StatelessWidget` | جدول أوامر البيع بـ 8 أعمدة (عبر `Table` داخل `SingleChildScrollView` أفقي) مع تذييل الترقيم وأزرار «السابق» و«التالي». |
| `OrderStatusBadge` | `StatelessWidget` | شارة حالة دائرية متعددة المصانع (`fromOrderStatus`, `fromDeliveryStatus`, `fromInvoicingStatus`, `fromPaymentStatus`) بـ 6 نغمات دلالية (`StatusBadgeTone`). |
| `OrderFourDimensionStatusStrip` | `StatelessWidget` | بطاقة تعرض رقم الأمر، العميل، سياسة الفوترة، النسخة (`v3`)، وشبكة متجاوبة (`4` أو `2` أو `1` أعمدة) من `_DimensionStatusCell` للأبعاد الأربعة. |
| `CreditBlockedAlertBanner` | `StatelessWidget` | شريط تنبيه أحمر يظهر عند تجاوز السقف الائتماني موضحاً رمز الخطأ `409 credit_blocked`. |
| `OrderLinesTable` | `StatelessWidget` | جدول بنود الأمر المحدد (`الصنف`, `الكمية`, `سعر الوحدة`, `الضريبة`, `إجمالي السطر`) مع عداد الأسطر. |
| `OrderApprovalsPanel` | `StatelessWidget` | لوحة سجل الاعتمادات المطلوبة؛ تعرض بطاقات `_ApprovalItemCard` مع شارة نوع الاعتماد (`DISCOUNT` / `CREDIT`) وحالته وتوضيح سياسة `SoD`. |
| `OrderStickySummaryCard` | `StatelessWidget` | بطاقة الملخص والإجراءات؛ تعرض `_SummaryMetricRow`، الإجمالي النهائي، زر «تأكيد الأمر»، زر «اعتماد الأمر» المقفل، تنبيه `SoD`، وزر «إلغاء الأمر». |
| `CancelOrderConfirmationDialog` | `StatelessWidget` | نافذة حوارية بحد أقصى للعرض `440px` لتأكيد الإلغاء النهائي لأمر البيع. |
| `SalesOrdersActionButton` | `StatefulWidget` | زر إجراءات موحد يدعم 5 أنماط (`SalesOrdersButtonVariant`) مع حالات التحويم والضغط والتركيز والتعطيل والتحميل. |

---

## 4. سلوك كل أداة (Widget Behavior & State Handling)

1. **الشريط العلوي والقائمة الجانبية**:
   - يبدّل زر القائمة `_isSidebarOpen` لإظهار/إخفاء القائمة على الشاشات العريضة (`>= 1024px`).
   - يظهر اسم المستخدم في `_UserProfileButton` عند عرض `>= 640px`، وتظهر شارة المستأجر والشركة عند عرض `>= 900px`.
   - العناصر المعطلة (`isDisabled == true`) في القائمة الجانبية لا تستجيب للنقر ويظهر مؤشر `SystemMouseCursors.forbidden`.

2. **جدول أوامر البيع (`SalesOrdersListTable`)**:
   - النقر على أي خلية (`_ClickableOrderCell`) يحدّث `_selectedIndex`، فيتحدث فوراً شريط الأبعاد الأربعة، تنبيه الحظر الائتماني، جدول البنود، سجل الاعتمادات، وبطاقة الملخص.
   - أزرار الترقيم «السابق» و«التالي» تتعطل تلقائياً عند الصفحة الأولى أو الأخيرة (`currentPage <= 1` أو `>= totalPages`).

3. **تأكيد أمر البيع (`_handleConfirmOrder`)**:
   - يكون زر «تأكيد الأمر» مفعّلاً فقط عندما تكون حالة الأمر `OrderStatus.pendingApproval`.
   - عند النقر، يدخل الزر حالة التحميل (`_isConfirming = true`) لمدة `550ms`، ثم تتحول حالة الأمر إلى `OrderStatus.confirmed`، ويستدعى `onOrderConfirmed` مع عرض `SnackBar` عائم يؤكد تثبيت لقطة الأسعار.

4. **زر «اعتماد الأمر» وسياسة فصل المهام (`SoD`)**:
   - يظهر زر «اعتماد الأمر» بالنمط المقفل (`disabledLocked`) مع `Tooltip` يشرح أن المستخدم الحالي لا يمكنه اعتماد مستند أنشأه أو طلبه، وعند وجود `order.hasSoDBlock` يظهر صندوق تحذير أصفر أسفل الزر.

5. **إلغاء أمر البيع (`_openCancelConfirmationModal`)**:
   - يتاح زر «إلغاء الأمر» ما لم تكن حالة الأمر `OrderStatus.cancelled`.
   - النقر يفتح `CancelOrderConfirmationDialog`؛ وإذا اختار المستخدم «تأكيد الإلغاء النهائي»، يدخل الزر حالة التحميل لمدة `400ms` ثم تتغير حالة الأمر إلى `OrderStatus.cancelled`، وتتعطل أزرار التأكيد والإلغاء مع استدعاء `onOrderCancelled` وإظهار `SnackBar` عائم.

---

## 5. الأنماط والتأثيرات البصرية (Styles & Transitions)

### أ. نظام الألوان والثيم (`SalesOrdersPalette` — WCAG 2.2 AA)

تلتزم الشاشة بالأسطح المسطحة وحدود `1px` بدون تدرجات لونية زخرفية:

| الدور اللوني | الوضع الفاتح (`light`) | الوضع الداكن (`dark`) | الاستخدام |
| :--- | :--- | :--- | :--- |
| `canvas` | `#F6F8FA` | `#0D1117` | خلفية الشاشة الرئيسية |
| `surface` | `#FFFFFF` | `#161B22` | البطاقات، الجداول، الشريط العلوي، والنافذة الحوارية |
| `onSurface` | `#1F2328` | `#F0F6FC` | النصوص والعناوين الرئيسية |
| `onSurfaceSecondary` | `#57606A` | `#9198A1` | التسميات الفرعية والتواريخ والعملات |
| `subtle` / `onSubtle` | `#EEF2F6` / `#1F2328` | `#1F2630` / `#F0F6FC` | رؤوس الجداول، خلايا الأبعاد، وبطاقات الاعتماد |
| `borderDefault` | `#D0D7DE` | `#30363D` | حدود البطاقات والجداول والفواصل |
| `borderControl` | `#858E98` | `#6E7681` | حدود الأزرار وعناصر التحكم |
| `primary` / `onPrimary` | `#0969DA` / `#FFFFFF` | `#4493F8` / `#0D1117` | أزرار الإجراءات الأساسية |
| `focusRing` | `#0550AE` | `#79C0FF` | حلقة التركيز بسمك `2px` |
| `info` / `onInfo` | `#DDF4FF` / `#0550AE` | `#12263A` / `#79C0FF` | الصف المحدد، عنصر القائمة النشط، وشارة `DISCOUNT` |
| `success` / `onSuccess` | `#DAFBE1` / `#116329` | `#122B1A` / `#56D364` | شارات «مؤكد»، «مكتمل»، «مفوتر بالكامل»، «مدفوع بالكامل» |
| `warning` / `onWarning` | `#FFF8C5` / `#7D4E00` | `#2B210B` / `#E3B341` | شارة «بانتظار الاعتماد»، «محظور بفصل المهام»، وتنبيه `SoD` |
| `danger` / `onDanger` | `#FFEBE9` / `#A40E26` | `#331418` / `#FF7B72` | شارة «ملغي»، تنبيه `409 credit_blocked`، وأزرار الإلغاء |

### ب. الخطوط والمسافات والانحناءات (`SalesOrdersTypography`, `SalesOrdersSpacing`, `SalesOrdersRadii`)

- **الخطوط**:
  - `IBM Plex Sans Arabic` للنصوص العامة (`display: 24px`, `heading: 18px`, `body: 14px`, `label: 13px`, `caption: 12px`).
  - `IBM Plex Mono` لأرقام الأوامر، الأكواد، الكميات، التواريخ، والمبالغ (`numeric` مع `FontFeature.tabularFigures()` وفرض `TextDirection.ltr`، وبدقة `3` منازل عشرية لعملة `YER` و`2` لبقية العملات عبر `formatOrderAmount`).
- **المسافات والانحناءات**: سلم مسافات ثابت (`4, 8, 12, 16, 24, 32`)، وانحناء `6px` للبطاقات وعناصر التحكم، و`9999px` للشارات الدائرية.

### ج. الحالات البصرية والانتقالات (`SalesOrdersMotion`)

- **ثوابت الحركة**: تعتمد الشاشة `SalesOrdersMotion.stateChange` (`100ms`) مع منحنى `Curves.easeOut` عبر `AnimatedContainer` في أزرار `SalesOrdersActionButton` و`SalesOrdersIconButton` و`_LanguageOption` و`_UserProfileButton` و`_SidebarNavTile`.
- **تفاعل الأزرار (`SalesOrdersActionButton`)**:
  - **التحويم والضغط**: تتغير شفافية الزر الأساسي إلى `0.9` عند التحويم و`0.82` عند الضغط (`_pressed`)، بينما يتحول زر `dangerOutlined` إلى خلفية `palette.danger` عند التحويم.
  - **التعطيل والتحميل**: تنخفض الشفافية إلى `0.5` في الأزرار الممتلئة مع تعطيل النقر وعرض `CircularProgressIndicator` بقطر `16px`.
  - **التركيز**: يرتفع سمك الإطار إلى `2px` بلون `palette.focusRing`.
- **تمييز الجدول**: يظهر الصف المحدد بخلفية `palette.info.withValues(alpha: 0.6)` مع تناوب الصفوف (`palette.subtle.withValues(alpha: 0.4)`).
