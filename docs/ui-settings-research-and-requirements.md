# بحث مرجعي ومنهجية بناء إعدادات واجهة المستخدم (UI Settings)

> **الغرض:** توثيق نتائج البحث من المصادر الرسمية والموثوقة حول ضوابط ومبادئ وتوصيات تصميم وبناء إعدادات واجهة المستخدم، ووضع منهجية عامة لتحديد متطلبات الإعدادات الخاصة بكل مشروع، ثم إسقاطها عمليًا على مشروع `sales_sector_frontend` (نظام إدارة المبيعات O2C).
> **تاريخ الإعداد:** `2026-12-17`

---

## القسم الأول: نتائج البحث في المصادر الرسمية حول إعدادات واجهة المستخدم

تتفق المرجعيات الهندسية والتصميمية الكبرى (**Material Design 3**، **Nielsen Norman Group**، **Apple HIG**، **Android Developers**، **Microsoft Fluent**، و**W3C WCAG 2.2**) على أن شاشة الإعدادات ليست "مكبًّا" لكل قرار تصميمي لم يُحسم، بل هي **واجهة مستخدم مستقلة** تخضع لقواعد صارمة في معمارية المعلومات، الاختيار الافتراضي، التفاعل، وإتاحة الوصول.

### 1. Material Design 3 (M3)

تركّز إرشادات Material Design 3 على جعل الإعدادات قابلة للمسح البصري السريع، متوقعة السلوك، ومتسقة مع بقية التطبيق:

- **التسمية ونقطة الدخول (Placement & Naming):**
  - يجب تسمية المدخل صراحةً **"Settings"** (أو **"الإعدادات"** بالعربية)، وتجنّب المرادفات الغامضة مثل *Options* أو *Preferences*.
  - في التطبيقات التي تستخدم **Navigation Drawer / Sidebar**، يوضع رابط الإعدادات في **الجزء السفلي** من القائمة (مباشرة قبل *Help & Feedback* إن وجد).
  - في التطبيقات التي تعتمد على شريط علوي بدون قائمة جانبية، يوضع في قائمة المزيد (Overflow Menu) أو قائمة الحساب.
- **ما يجب استبعاده من شاشة الإعدادات:**
  - إدارة الحسابات وتبديلها (تُدار من مبدّل الحسابات في الهيدر/التدفق الرئيسي).
  - معلومات الإصدار والتراخيص القانونية المطوّلة (تُفصل في قسم أو صفحة *About / حول التطبيق* عند التوسع).
- **معمارية المعلومات والتجميع:**
  - ترتيب الإعدادات الأكثر استخدامًا وأهمية في الأعلى.
  - عدم تكديس أعداد كبيرة من الخيارات في صفحة واحدة؛ استخدام **شاشات فرعية** أو تبويبات/أقسام واضحة عند تعدد الفئات.
  - إقران كل إعداد بنص مساعد (Supporting Text) يوضح وظيفته أو **حالته النشطة الحالية** (مثل: `المظهر: داكن`).
- **المكونات الموصى بها في M3:**
  - **List Items** ذات سطر واحد أو سطرين مع أيقونة دلالية في البداية (`Leading Icon`).
  - **Switch** للخيارات الثنائية (تشغيل/إيقاف).
  - **Radio Buttons / Segmented Button / Dialog / Menu** للاختيار الأحادي من قائمة محدودة.
  - **Dividers** أو حاويات بطاقات متسقة لفصل المجموعات، مع الالتزام بأدوار الألوان (`onSurfaceVariant` للنص الثانوي) وطبقات الحالة (Hover/Focus/Pressed).

### 2. Nielsen Norman Group (NN/g) — مبادئ تجربة المستخدم في الإعدادات

تُبرز أبحاث NN/g حول التخصيص (Customization & Preferences) الحقائق والضوابط التالية:

1. **أولوية القيم الافتراضية الممتازة (Prioritize Great Defaults):**
   - تشير دراسات NN/g إلى أن **الغالبية العظمى من المستخدمين لا يفتحون صفحة الإعدادات أبدًا** ويعتمدون على الحالة الافتراضية.
   - لذا يجب أن تكون التجربة الافتراضية متماسكة ومثالية، وألّا تُستخدم الإعدادات كذريعة لتأجيل حسم الخلافات التصميمية.
2. **التخصيص السياقي مقابل الذهاب إلى الإعدادات (In-Context vs. Excursions):**
   - كلما أمكن، وفّر خيارات العرض السريعة داخل سياق العمل نفسه (مثل تبديل اللغة أو المظهر في الشريط العلوي، أو عدد الصفوف في شريط الجدول) بدل إجبار المستخدم على مغادرة مهمته والانتقال إلى شاشة الإعدادات.
   - **تذكّر اختيارات المستخدم:** إذا غيّر المستخدم تفضيلًا (مثل حجم الصفحة أو الكثافة أو اللغة)، يجب حفظه واستعادته تلقائيًا في الزيارات اللاحقة.
3. **تجنّب إغراق الخيارات (Choice Overload):**
   - عالج شاشة الإعدادات كواجهة كاملة لها معمارية معلومات واضحة، وتقسيم منطقي (Chunking)، ولغة بشرية واضحة خالية من المصطلحات التقنية الداخلية.
4. **التغذية الراجعة الفورية والوضوح في الحفظ (Feedback & Predictability):**
   - وضّح آلية الحفظ: إمّا **حفظ وتطبيق فوري (Auto-save)** مع إشارة تأكيد لطيفة، أو **حفظ صريح (Explicit Save)** بزر بارز عند وجود تعديلات متعددة مترابطة.
5. **إدارة الأوضاع بأمان (Minimize Hidden Modes):**
   - لأن الإعدادات قد تغيّر سلوك الواجهة (Modes)، يجب أن تكون الحالة المختارة مرئية وواضحة لتفادي الأخطاء عالية الأثر (خاصة في الأنظمة المالية والتشغيلية).

### 3. Android Developers — إرشادات تصميم وهندسة الإعدادات

تؤكد وثائق Android الرسمية على الضوابط البنيوية التالية:

- **تقديم نظرة شاملة سريعة (Good Overview):** يجب أن يتمكن المستخدم من مسح الشاشة العليا للإعدادات وفهم الإعدادات الأساسية وحالاتها الحالية بنظرة واحدة.
- **حدود الكثافة في الشاشة الواحدة:** يُوصى بألا يتجاوز عدد العناصر في الشاشة الواحدة **10 إلى 15 عنصرًا** كحد أقصى قبل تقسيمها إلى شاشات فرعية أو أقسام منظمة.
- **قاعدة "لا تجعل كل شيء إعدادًا" (Avoid Setting Everything):** لا تُدرج خيارًا في الإعدادات إلا إذا كان يغيّر سلوك التطبيق بشكل دائم وملموس ويحتاج المستخدم الفعلي لتعديله.

### 4. Apple Human Interface Guidelines (HIG)

- **الاندماج مع تفضيلات النظام (System Integration):** يجب أن تحترم التطبيقات إعدادات نظام التشغيل تلقائيًا (مثل الوضع الداكن، تكبير الخط، زيادة التباين، وتقليل الحركة `Reduce Motion`) دون إجبار المستخدم على إعادة ضبطها يدويًا، مع إمكانية توفير تجاوز صريح داخل التطبيق عند الحاجة.
- **الاتساق مع أعراف المنصة:** وضع الإعدادات في الموضع المتوقع لكل منصة، وتجنّب إقحام شاشات إعدادات معقدة في التدفقات السريعة.

### 5. Microsoft Fluent / Windows App Settings Guidelines

- **التمييز بين أوامر العمل والإعدادات:** الإعدادات مخصصة للخيارات التي **لا تتطلب تعديلًا متكررًا لحظيًا** أثناء العمل؛ أما أوامر سير العمل اليومي فتبقى في أشرطة الأدوات واللوحات.
- **الاستجابة الفورية:** تفضيل التطبيق الفوري للتغيير دون الحاجة لزر "حفظ" متى كان ذلك آمنًا وممكنًا.
- **ضوابط اختيار المكونات:**
  - `Toggle Switch` للخيارات الثنائية (On/Off).
  - `Radio Buttons` أو `Segmented Control` للاختيار من بين **5 خيارات فأقل**.
  - `Dropdown / ComboBox` للاختيار من **أكثر من 5 خيارات**.
- **نقطة الدخول:** تثبيت الإعدادات في أسفل لوحة التنقل (`NavigationView`) أو بأيقونة الترس في الشريط العلوي إذا لم توجد قائمة جانبية.

### 6. W3C WCAG 2.2 Level AA — ضوابط إتاحة الوصول في الإعدادات

- **تشغيل لوحة المفاتيح (`2.1.1`, `2.4.7`, `2.4.11`):** جميع مفاتيح التبديل والأزرار والقوائم قابلة للوصول عبر `Tab` و`Enter`/`Space` مع حلقة تركيز واضحة (`>= 2px`).
- **التباين اللوني (`1.4.3`, `1.4.11`):** تباين `>= 4.5:1` للنصوص، و`>= 3:1` لحدود عناصر التحكم (مثل حدود `Switch` و`Radio` وحقول الإدخال).
- **عدم الاعتماد على اللون وحده (`1.4.1`):** إقران حالات التفعيل/التعطيل أو التحذيرات بنص واضح وأيقونة.
- **تقليل الحركة (`2.3.3`):** احترام `MediaQuery.disableAnimations` / `prefers-reduced-motion` وتوفير خيار مساند عند الحاجة.
- **منع الأخطاء (`3.3.4`):** طلب تأكيد صريح قبل الإجراءات غير القابلة للتراجع مثل **إعادة ضبط الإعدادات الافتراضية** أو مسح التفضيلات.

---

## القسم الثاني: منهجية تحديد متطلبات بناء الإعدادات الخاصة بكل مشروع

لتحديد ما يجب أن تحتويه شاشة الإعدادات في **أي مشروع برمجي** (وعدم الاكتفاء بقائمة تقليدية منسوخة)، يُتبع الإطار المنهجي التالي من 6 خطوات:

### الخطوة 1: جرد القرارات الثابتة مقابل القابلة للتخصيص

راجع وثائق المتطلبات والقرارات المعمارية (`Decision Log`, `NFRs`, `Domain Rules`) وصنّف كل سلوك في الواجهة إلى:

- **قرار مُلزم على مستوى المؤسسة/النظام (Locked Policy):** لا يُسمح للمستخدم بتغييره (مثل: المنطقة الزمنية المحاسبية، التقويم الرسمي، العملة الأساسية، سياسة عدم العمل دون اتصال). *يُعرض للقراءة فقط عند الحاجة للتوضيح ولا يُوضع كخيار تعديل.*
- **تفضيل قابل للتخصيص (Configurable Preference):** يختلف باختلاف راحة المستخدم أو جهاز العرض (مثل: المظهر، اللغة، كثافة الجداول، حجم الصفحة الافتراضي).

### الخطوة 2: تحليل المستخدمين والأدوار وسياقات العمل (Actors & Workflows)

اسأل عن كل فئة مستخدمين في المشروع:

- هل يستخدم التطبيق **يوميًا لساعات طويلة** على بيانات كثيفة (يحتاج كثافة عرض `Compact/Standard` وحجم صفحة افتراضي) أم **بشكل عرضي**؟
- هل يوجد تباين في الصلاحيات (`RBAC`)؟ يجب فصل **تفضيلات المستخدم الشخصية** (متاحة للجميع) عن **إعدادات الإدارة/النظام** (مقيدة بصلاحية إدارية وتحتاج Endpoints في الخادم).

### الخطوة 3: تحليل قيود المنصة والأمن والتخزين (Platform & Security Boundaries)

- **نطاق التخزين:** ما البيانات المسموح بحفظها محليًا (`SharedPreferences` / `localStorage`) وما البيانات الممنوعة أمنيًا (مثل التوكنات، المسودات المالية، بيانات العملاء الحساسة)؟
- **نطاق المزامنة:** هل التفضيل محلي **لكل جهاز/متصفح** (مثل المظهر، طي القائمة الجانبية) أم يجب أن يتبع **حساب المستخدم عبر الخادم** (مثل تفضيلات الإشعارات أو التوقيع المعتمد)؟ إذا لم توجد واجهة برمجية (API) في الخادم لحفظ التفضيلات، تبقى الإعدادات محلية صراحةً.

### الخطوة 4: تطبيق مرشّح "هل يستحق أن يكون إعدادًا؟" (The Settings Filter)

لكل مرشح محتمل، طبّق 4 أسئلة تصفية (مستمدة من NN/g وAndroid):

1. هل يقدّم قيمة حقيقية ملموسة للمستخدم تبرر تعقيد الواجهة؟
2. هل يتغير نادرًا/بشكل مستمر (إعداد) أم لحظيًا أثناء المهمة (أداة سياقية داخل الشاشة)؟
3. هل توجد قيمة افتراضية ذكية تغني عنه؟
4. هل يمكن تطبيقه واختباره بالكامل بالبنية الحالية للنظام دون كسر العقود؟

### الخطوة 5: تحديد مكان التنفيذ ونقطة الدخول (Placement & Interaction Model)

- **داخل السياق (In-context):** للتبديل السريع أثناء العمل (مثل زر اللغة أو المظهر في الشريط العلوي).
- **داخل شاشة الإعدادات (Settings Screen):** للخيارات الأقل تكرارًا أو التي تتطلب شرحًا ومقارنة (مثل: وضع النظام/الفاتح/الداكن، كثافة الجداول، تفضيلات الوصول، معلومات الجلسة، إعادة الضبط).

### الخطوة 6: توثيق مصفوفة متطلبات الإعدادات (Settings Requirement Matrix)

تُوثّق النتيجة النهائية في جدول موحد يحدد لكل إعداد:
`المعرف` | `الفئة` | `نوع أداة التحكم` | `القيمة الافتراضية` | `آلية الحفظ (Local/Backend)` | `نطاق الأثر (فوري/إعادة تحميل)` | `الأدوار المسموح لها` | `المرجع الحاكم`.

---

## القسم الثالث: تحليل مشروع `sales_sector_frontend` وتحديد متطلبات الإعدادات

### 1. تحليل الوضع الراهن في المشروع (As-Is Analysis)

بمراجعة الشيفرة المصدرية والوثائق المعمارية وتجربة المستخدم في المستودع:

| المجال | الوضع الحالي في الكود | الفجوة / الملاحظة |
| :--- | :--- | :--- |
| **إدارة حالة الواجهة** | [`AppUiStateController`](../lib/ui/state/app_ui_state_controller.dart) يدير `locale` (`ar` افتراضي، `en`) و`themeMode` (`system`/`light`/`dark`). | **يُحفظ `themeMode` فقط** في `SharedPreferences` (`sales.theme_mode`)؛ أما `locale` فلا يُحفظ عند التبديل! |
| **كثافة العرض** | [`design_tokens.dart`](../lib/core/themes/design_tokens.dart) و[`sales_theme.dart`](../lib/core/themes/sales_theme.dart) و[`sales_core_theme.dart`](../lib/core/themes/sales_core_theme.dart) تدعم بالفعل `SalesDensity.standard` و`SalesDensity.compact` (`light`, `dark`, `lightCompact`, `darkCompact`). | البنية جاهزة تمامًا، لكنها **غير مربوطة** بـ `AppUiStateController` ولا يملك المستخدم خيار تبديلها أو حفظها. |
| **الشريط العلوي والجانبي** | [`AppTopUtilityBar`](../lib/ui/layouts/app_top_utility_bar.dart) فيه أزرار سريعة للغة والمظهر، وقائمة مستخدم ثابتة النص (`مدير المبيعات`، و`onSelected: (_) {}` غير موصل). [`AppShell`](../lib/ui/layouts/app_shell.dart) يدير `_sidebarCollapsed` في الذاكرة فقط. | لا يوجد مدخل لشاشة الإعدادات، ولا يُحفظ تفضيل طيّ الشريط الجانبي، كما أن قائمة المستخدم غير مربوطة فعليًا بالجلسة. |
| **التوجيه (Routing)** | [`AppRoutes`](../lib/ui/routes/app_routes.dart) و[`AppRouter`](../lib/ui/routes/app_router.dart) يغطيان شاشات O2C الـ 10. | لا يوجد مسار `/settings`. |
| **الجداول وحجم الصفحة** | [`customers_screen.dart`](../lib/ui/screens/customers/customers_screen.dart) و[`commercial_aging_tab.dart`](../lib/ui/screens/reports/tabs/commercial_aging_tab.dart) و[`customers_controller.dart`](../lib/application/features/customers/customers_controller.dart) تستخدم أحجام صفحات متباينة (`20`، `50`، `100`، وبحد أقصى `<= 200`). | لا يوجد تفضيل موحد لحجم الصفحة الافتراضي رغم اعتماده في `UX-DEC-008` (`default 20`, `<= 200`). |
| **الجلسة والبيئة** | [`SessionScope`](../lib/core/network/session_controller.dart) يوفر `tenantId`, `companyId`, `userId`, `roles`, `permissions`؛ و[`AppConfig`](../lib/core/config/app_config.dart) يوفر `environment` و`apiBaseUrl`. | لا توجد شاشة تعرض للمستخدم تفاصيل جلسته وبيئته الحالية وإصدار التطبيق. |
| **القيود المعمارية والوثائق** | [`localization.md`](ux/localization.md)، [`accessibility.md`](ux/accessibility.md)، [`decision-log.md`](ux/decision-log.md). | تلزم بـ `ar` كلغة ابتدائية واحتياطية، وتثبيت `Asia/Aden` والتقويم الميلادي (`UX-DEC-007`)، ومنع حفظ مسودات مالية محليًا (`UX-DEC-005`)، ومنع العمل دون اتصال (`UX-DEC-009`). |

### 2. ما هو مطلوب لبناء إعدادات واجهة المستخدم في `sales_sector_frontend`

#### أ. المتطلبات الوظيفية ومصفوفة الإعدادات المطلوبة

| المعرّف | الفئة | الإعداد / العنصر | الأداة المقترحة (M3) | القيم والقيمة الافتراضية | الحفظ والأثر | المرجع الحاكم |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `SET-001` | المظهر والعرض | **وضع المظهر (Theme Mode)** | `SegmentedButton` أو `RadioListTile` | `النظام (system)` (افتراضي) / `فاتح (light)` / `داكن (dark)` | `SharedPreferences` (`sales.theme_mode`) — فوري | `UX-DEC-014` |
| `SET-002` | المظهر والعرض | **كثافة الواجهة (UI Density)** | `SegmentedButton` أو `RadioListTile` | `قياسي (standard)` (افتراضي) / `مضغوط (compact)` | `SharedPreferences` (`sales.density`) — فوري عبر `SalesTheme.themeFor` | `design_tokens.dart` |
| `SET-003` | اللغة والمنطقة | **لغة الواجهة (Language)** | `SegmentedButton` أو `RadioListTile` | `العربية (ar)` (افتراضي واحتياطي) / `English (en)` | `SharedPreferences` (`sales.locale`) — فوري مع عكس الاتجاه `RTL/LTR` | `UX-DEC-007` |
| `SET-004` | اللغة والمنطقة | **التوقيت والتقويم وصيغة التاريخ** | بطاقة معلومات للقراءة فقط (`Info Row`) | `Asia/Aden (UTC+03:00)`، `التقويم الميلادي`، `YYYY-MM-DD` | ثابت (غير قابل للتعديل) — توضيح السياسة ومنع الالتباس | `UX-DEC-007` |
| `SET-005` | مساحة العمل | **حجم الصفحة الافتراضي للجداول** | `DropdownMenu` / `Radio` | `20` (افتراضي) / `50` / `100` (بحد أقصى `<= 200`) | `SharedPreferences` (`sales.default_page_size`) — للشاشات الجديدة | `UX-DEC-008` |
| `SET-006` | مساحة العمل | **طيّ الشريط الجانبي افتراضيًا** | `SwitchListTile` | `false` (موسّع افتراضيًا على سطح المكتب) | `SharedPreferences` (`sales.sidebar_collapsed`) — فوري ومستمر | `AppShell` |
| `SET-007` | إتاحة الوصول | **تقليل الحركة (Reduced Motion)** | `SwitchListTile` | `false` (يتبع نظام التشغيل افتراضيًا) | `SharedPreferences` (`sales.reduce_motion`) — فوري | `UX-A11Y-008` |
| `SET-008` | الجلسة والنظام | **ملخص الجلسة والبيئة** | بطاقة معلومات للقراءة فقط | `userId`, `tenantId`, `companyId`, `roles`, `environment`, `version` | مشتق من `SessionScope` و`AppConfig` و`1.0.0+1` | `SessionScope` |
| `SET-009` | الصيانة | **إعادة ضبط الإعدادات الافتراضية** | `OutlinedButton` + `SalesConfirmDialog` | يعيد `themeMode`, `density`, `locale`, `pageSize`, `sidebarCollapsed`, `reduceMotion` | يمسح مفاتيح `sales.*` في `SharedPreferences` فقط (لا يمس `TokenStorageProvider`) | `WCAG 3.3.4` |

#### ب. التعديلات المعمارية المطلوبة في الكود

1. **طبقة الحالة (`lib/ui/state/app_ui_state_controller.dart`):**
   - توسيع `AppUiStateController` ليشمل: `locale` (مع الحفظ في `SharedPreferences`), `density` (`SalesDensity`), `defaultPageSize` (`int`), `sidebarCollapsed` (`bool`), `reduceMotion` (`bool`), ودالة `resetToDefaults()`.
   - التحقق من استعادة التفضيلات عند التهيئة قبل أول رسم (`SalesApp` / `main.dart`) لمنع وميض المظهر أو اللغة.
2. **ربط الثيم في `lib/app/sales_app.dart`:**
   - تمرير `density: _uiState.density` عند بناء `theme` و`darkTheme` عبر `_theme.themeFor(brightness: ..., density: _uiState.density)`.
   - مراعاة `reduceMotion` عبر `MediaQuery` أو `ThemeData.pageTransitionsTheme` عند تفعيله.
3. **التوجيه والدخول (`AppRoutes`, `AppRouter`, `AppSidebar`, `AppTopUtilityBar`):**
   - إضافة مسار `AppRoutes.settings = '/settings'` في [`app_routes.dart`](../lib/ui/routes/app_routes.dart) و[`app_router.dart`](../lib/ui/routes/app_router.dart) بحيث يكون متاحًا لأي مستخدم مصادق عليه (`isAuthenticated`) دون اشتراط صلاحية مبيعات محددة، مع احترام `DirtyFormGuard`.
   - إضافة عنصر **"الإعدادات / Settings"** في أسفل [`AppSidebar`](../lib/ui/layouts/app_sidebar.dart) (وفق M3 وFluent)، وفي قائمة المستخدم في [`AppTopUtilityBar`](../lib/ui/layouts/app_top_utility_bar.dart) (مع ربط خيار تسجيل الخروج بـ `AuthService.logout()`).
   - الإبقاء على الأزرار السريعة للغة والمظهر في `AppTopUtilityBar` كاختصارات سياقية (وفق NN/g) تعمل بالتزامن مع شاشة الإعدادات.
4. **شاشة الإعدادات (`lib/ui/screens/settings/settings_screen.dart`):**
   - تصميم متجاوب (Responsive) بعرض قراءة مريح (مثل `maxWidth: 840px` على سطح المكتب) يستخدم بطاقات/أقسام واضحة من `SalesThemeTokens` (تباين WCAG 2.2 AA، مسافات `SalesSpacing`، انحناءات `SalesBorderRadius`).
   - دعم كامل للغتين (`ar` RTL و`en` LTR) وتغليف المعرّفات التقنية (`tenantId`, `companyId`, `userId`) بـ `Directionality(textDirection: TextDirection.ltr)` وفق قواعد Bidi في `localization.md`.
   - تغذية راجعة فورية عند التعديل (تطبيق مباشر + إشعار لطيف/مؤشر حفظ عند الحاجة)، وتأكيد صريح عبر `SalesConfirmDialog` قبل إعادة الضبط.

#### ج. ما يجب استبعاده صراحةً (Out of Scope / Prohibited)

1. **إعدادات المنطقة الزمنية أو التقويم الهجري:** مستبعدة بقرار معتمد (`UX-DEC-007`: `Asia/Aden` والتقويم الميلادي ثابتان).
2. **حفظ أي مسودات نماذج أو بيانات مالية أو توكنات في `SharedPreferences`:** ممنوع أمنيًا وفق `UX-DEC-005` و`P1-03` (التوكنات تبقى حصرًا في `flutter_secure_storage`).
3. **إعدادات العمل دون اتصال أو المزامنة المحلية:** غير مدعومة بقرار معتمد (`UX-DEC-009`).
4. **إعدادات النظام الإدارية (إدارة المستخدمين، الصلاحيات، DLQ، إعدادات الضرائب/العملات):** لا تنتمي لإعدادات واجهة المستخدم الشخصية وتنقصها نقاط نهاية الخادم (`GAP-011..014`).
5. **إعدادات الإشعارات الفورية (Push/Email):** لا توجد بنية إشعارات أو تفضيلات خادم في العقود الحالية.

---

## المراجع الرسمية المعتمدة

1. **Material Design 3 (M3)** — Patterns & Components (Lists, Selection Controls, Navigation Drawer, Dynamic Color): `m3.material.io`
2. **Nielsen Norman Group (NN/g)** — *Customization vs. Personalization*, *Settings & Preferences UI Guidelines*, *Choice Overload & Defaults*: `nngroup.com`
3. **Android Developers** — *Settings Guide & Design Guidelines*: `developer.android.com/develop/ui/views/components/settings` و`developer.android.com/design/ui/mobile/guides/patterns/settings`
4. **Apple Human Interface Guidelines (HIG)** — *Settings, Accessibility, Platform Integration*: `developer.apple.com/design/human-interface-guidelines`
5. **Microsoft Fluent / Windows App Design** — *App Settings Guidelines*: `learn.microsoft.com/en-us/windows/apps/design/app-settings`
6. **W3C WCAG 2.2** — *Web Content Accessibility Guidelines (Level AA)*: `w3.org/TR/WCAG22`
7. **وثائق المشروع الداخلية:** [`docs/ux/localization.md`](ux/localization.md)، [`docs/ux/accessibility.md`](ux/accessibility.md)، [`docs/ux/decision-log.md`](ux/decision-log.md)، [`lib/core/themes/design_tokens.dart`](../lib/core/themes/design_tokens.dart)، [`lib/ui/state/app_ui_state_controller.dart`](../lib/ui/state/app_ui_state_controller.dart).
