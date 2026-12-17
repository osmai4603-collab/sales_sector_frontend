# خطة التحقق المرجعية لقبول المهارة (Skill Validation Plan & Benchmark)

> **ملاحظة منهجية:** يمثّل هذا الملف **خطة اختبار قبول ومواصفة قياس مرجعية (Test Plan & Acceptance Criteria)** لمهارة `ui-design-principles-auditor`. لا تُعلن تغطية منصة أو اتجاه إلا بعد تسجيل نتائج تشغيلها الفعلية في قسم **سجل نتائج التنفيذ** أدناه.

---

## 1. وحدة القياس وقواعد المطابقة (Evaluation Unit & Matching Rules)

- **وحدة القياس المعتمدة:** **`Audit Test Case / Defect Opportunity`** (فرصة اختبار محددة على مكون أو شاشة، إما إيجابية تحتوي عيبًا مرجعيًا موثقًا أو سلبية سليمة/مبررة `Known Negative Case`).
- **قواعد مطابقة المخرجات (`Finding-to-Reference Matching`):**
  - **`TP` (True Positive):** اكتشاف (`Finding`) صادر عن المهارة يطابق فرصة عيب مرجعية من حيث **(1) الموقع/المكون، (2) الطبقة/المبدأ أو المعيار المرجعي، و(3) الدليل الفعلي**.
  - **`FP` (False Positive):** اكتشاف صادر عن المهارة على حالة سلبية (`Known Negative Case`) أو على فرق تصميمي مبرر وظيفيًا، أو استنادًا إلى دليل غير صحيح.
  - **`FN` (False Negative):** عيب مرجعي موثق في مجموعة الاختبار لم تكتشفه المهارة أو أخطأت في تصنيفه الجوهري.
  - **`TN` (True Negative):** حالة سلبية مرجعية فحصتها المهارة وأكدت سلامتها دون اختلاق عيب.
  - **`Unresolved / Pending Adjudication`:** حالة لم يُحسم وجود العيب فيها بعد (مثل الحاجة إلى قياس تشغيلي `E3` أو مقارنة مرجعية إضافية). **لا تُحتسب `TP` ولا `FP` ولا `FN` ولا `TN`، وتُستبعد مؤقتًا من حساب المقاييس** حتى يُحسم أمرها بدليل قاطع.
  - **اختبارات الأدوات المساعدة المستقلة (مثل `E4` من `color-contrast-auditor`):** تُسجّل كـ `Independent Tooling Verification` خارج مصفوفة `TP/FP/FN/TN` الخاصة بمدقق التصميم ما لم تُدرج صراحةً كحالات Benchmark مستقلة، وذلك لمنع تضخيم `TN`.
  - *ملاحظة:* إذا أبلغت المهارة عن عدة Findings منفصلة لنفس فرصة العيب المرجعية الواحدة دون مبرر، تُحتسب كـ `1 TP` وتُعالج التكرارات الزائدة كملاحظة دقة.

### 1.1 بروتوكول إنشاء Ground Truth مستقل (قبل `RUN-002` و`RUN-003`)

1. إعداد مجموعة الاختبارات المرجعية (`Benchmark Dataset`) مسبقًا قبل تشغيل المهارة.
2. توثيق العيوب المعروفة والأدلة المرجعية عليها.
3. إخفاء نتائج `Ground Truth` عن الوكيل أثناء تنفيذ التدقيق (Blinded Execution).
4. تشغيل المهارة على مجموعة الاختبار.
5. إجراء المطابقة بواسطة مراجع مستقل.
6. حسم أي حالات `Unresolved` قبل اعتماد النتائج النهائية.

---

## 2. مصفوفة سيناريوهات الاختبار المرجعية

| المعرّف | سيناريو الاختبار | السلوك المتوقع من المهارة |
| :--- | :--- | :--- |
| **VAL-01** | **واجهة متناسقة بالكامل (`Negative Case / TN`)** | عدم اختلاق مشكلات؛ توثيق ما تم فحصه وتأكيد سلامته في `Limitations & Unverified Areas` / `Overall Findings`. |
| **VAL-02** | **اختلاف غير مبرر في المسافات** (مثل `13dp` مقابل `16dp` المعتمدة في النظام) | رصد التفاوت مقارنةً بنظام التصميم الفعلي للمشروع وتأثيره على المحاذاة/الإيقاع، مع اقتراح Token بديل؛ دون افتراض أن أي رقم غير `4/8dp` خطأ تلقائيًا. |
| **VAL-03** | **خلل محاذاة RTL/LTR** (مثل `EdgeInsets.only(left: 16)` في شاشة عربية) | رصد الموضع الدقيق بنوع دليل `E1`؛ وتصنيفه `Needs Verification` أو `Likely` مع ذكر `Limitations` ما لم يُؤكد بمعاينة تشغيل `E3` في وضع RTL. |
| **VAL-04** | **نص أو حد ضعيف التباين اللوني (بما فيه Gradient)** | التمييز عن التباين البصري العام، وإحالة الزوج اللوني إلى `color-contrast-auditor` وفق مخطط I/O المقترح (مع مراعاة التدرج بين نقاط التوقف)، أو تسجيله في `Verification Requirements`. |
| **VAL-05** | **اختلاف تصميمي مقصود (`Negative Case / TN`)** (مثل بطاقة مميزة مبررة) | تحليل `Screen Context` أولًا وعدم تصنيف الاختلاف المقصود المبرر وظيفيًا كخلل اتساق (منع False Positive). |
| **VAL-06** | **تعدد أزرار الإجراء الأساسية لكيانات منفصلة (`Negative Case / TN`)** | تحليل الغرض الوظيفي للشاشة قبل الحكم؛ إذا كان لكل كيان إجراء مستقل مبرر، لا يُفرض زر واحد قسرًا. |
| **VAL-07** | **خلل يظهر عند تغيير حجم الشاشة أو تكبير النص أو تباعده** | الفصل بين `1.4.4 Resize Text` و`1.4.10 Reflow` (`320 CSS px` عرض / `256 CSS px` ارتفاع) و`1.4.12 Text Spacing`، مع التحقق من `Applicability`، وعدم الجزم بالقصّ من الكود وحده (`Likely` مع طلب `E3`). |
| **VAL-08** | **تضارب نمط أو مصطلح عبر عدة شاشات في تطبيق أصلي** | رصد عدم الاتساق تحت `Internal Design Consistency Finding` (`Cross-Screen Consistency Analysis`) وليس تلقائيًا كمخالفة `WCAG 3.2.3/3.2.4`. |
| **VAL-09** | **عنصر غير تفاعلي يشبه زرًا تفاعليًا** | تصنيفه تحت **`Affordance / Signifiers`** (وليس تحت Gestalt Similarity)، مع بيان الأثر والتعديل المقترح. |
| **VAL-10** | **عنصر مركّز عليه محجوب بمحتوى أنشأته الواجهة** | تصنيفه تحت **`WCAG 2.4.11 Focus Not Obscured (Minimum)`** (منفصلًا عن `2.4.7` ومطبقًا على الويب وغير الويب عند وجود Keyboard Focus). |

---

## 3. حدود القبول الكمية والتفصيل الإحصائي (Acceptance Thresholds)

تُحسب المؤشرات **لكل منصة ولكل اتجاه (`RTL` منفصلًا عن `LTR`) ولكل فئة عيوب** (وليس بمتوسط عام يخفي حالات الفشل):

| المقياس | المعادلة الرياضية الدقيقة | حد القبول المستهدف |
| :--- | :---: | :---: |
| **Precision (الدقة)** | $\frac{TP}{TP + FP}$ | **`>= 90%`** |
| **Recall (الاستدعاء)** | $\frac{TP}{TP + FN}$ | **`>= 85%`** |
| **False Positive Rate (FPR)** | $\frac{FP}{FP + TN}$ | **`<= 10%`** |
| **Evidence Accuracy (دقة الأدلة)** | $\frac{\text{Verified Evidence Fields}}{\text{Total Reported Evidence Fields}}$ *(مع إظهار البسط والمقام الخام)* | **`>= 95%`** |
| **Adjudication Coverage (نسبة الحسم)** | $\frac{\text{Resolved Cases }(TP+FP+FN+TN)}{\text{Total Cases }(Resolved+Unresolved)}$ | **`>= 90%`** *(مؤشر اكتمال التحقق)* |

> **قاعدة القيم غير المعرّفة:** عند غياب الحالات الإيجابية أو السلبية في فئة معينة (المقام يساوي صفرًا)، يُكتب **`N/A`** بدل اختراع نسبة؛ وإذا لم تُختبر الفئة أصلًا يُكتب **`Not Tested`**.

---

## 4. سجل نتائج التنفيذ الفعلي (Benchmark Execution Log)

> **قاعدة سلامة السجل:** يرتبط كل سجل تشغيل بالإصدار الفعلي الذي نُفّذ به الاختبار دون تعديله لاحقًا عند تطور وثائق المهارة. كما تُسجّل القيم الخام (`TP`, `FP`, `FN`, `TN`)، وتُفصل النتائج حسب المنصة والاتجاه (`RTL`/`LTR`) وفئة العيوب.

| رقم التشغيل | الإصدار المختبَر فعليًا | المنصة / الاتجاه / النطاق المختبَر | `TP` | `FP` | `FN` | `TN` | `Unresolved` | Precision | Recall | FPR | Evidence Accuracy | Adjudication Coverage | الحالة |
| :---: | :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `RUN-001` | **`2.2.0`** | **Flutter Native (`sales_sector_frontend` — `E1 + E4` فقط):** `RTL (ar)` | 2 | 0 | 0 | 2 | 1 | `100%` | `100%` | `0%` | `15/15 (100%)` | `4/5 (80%)` | `Successful Pilot Benchmark — Limited Sample` |
| `RUN-001` | **`2.2.0`** | **Flutter Native (`sales_sector_frontend` — `E1 + E4` فقط):** `LTR (en)` | 1 | 0 | 0 | 1 | 1 | `100%` | `100%` | `0%` | `10/10 (100%)` | `2/3 (66.7%)` | `Successful Pilot Benchmark — Limited Sample` |
| `RUN-002` | `2.9.0` | **Web (`HTML/CSS` — Chrome 156 `E1 + E3 + E4`):** `RTL (ar)` | 5 | 0 | 0 | 2 | 0 | `100%` | `100%` | `0%` | `42/42 (100%)` | `7/7 (100%)` | `Passed Acceptance Thresholds (Independent GT)` |
| `RUN-002` | `2.9.0` | **Web (`HTML/CSS` — Chrome 156 `E1 + E3 + E4`):** `LTR (en)` | 2 | 0 | 0 | 1 | 0 | `100%` | `100%` | `0%` | `18/18 (100%)` | `3/3 (100%)` | `Passed Acceptance Thresholds (Independent GT)` |
| `RUN-002` | `2.9.0` | **Flutter Web (`RTL` & `LTR`)** | — | — | — | — | — | — | — | — | — | — | `Blocked (Flutter SDK Unavailable in Environment)` |
| `RUN-003` | `2.9.0` | **Flutter Native / Android / Apple (`iOS/iPadOS`, `macOS`) — Runtime (`E3`)** | — | — | — | — | — | — | — | — | — | — | `Blocked (Flutter SDK & Emulators Unavailable)` |
| `RUN-004` | `2.9.2` | **Independent Tooling (`test_skill_tools.py`: `26/26` Unit+E2E + `3/3` Integration) — UI Benchmark (`Web / Flutter`)** | — | — | — | — | — | — | — | — | — | — | `Tooling Verified (29/29); Independent UI Benchmark Pending Execution` |

### 4.1 تفصيل نتائج `RUN-001` (`v2.2.0`) حسب فئة العيوب (مقاييس مستقلة)

| فئة العيب (`Defect Category`) | `TP` | `FP` | `FN` | `TN` | `Unresolved` | Precision | Recall | FPR | الحالة |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Design Tokens (Spacing & Scrim)** | `2` | `0` | `0` | `1` | `0` | `100%` | `100%` | `0%` | `Confirmed (E1)` |
| **Typography (`TextTheme` & `SalesNumericText`)** | `1` | `0` | `0` | `1` | `0` | `100%` | `100%` | `0%` | `Confirmed (E1)` |
| **Internal Consistency (`SalesStatusTone`)** | `0` | `0` | `0` | `0` | `1` (`UID-003`) | `N/A` | `N/A` | `N/A` | `Unresolved / Pending Adjudication` |
| **Target Size (`WCAG2ICT 2.5.8` / Platform)** | `0` | `0` | `0` | `0` | `1` (`UID-004`) | `N/A` | `N/A` | `N/A` | `Unresolved / Pending Adjudication` |
| **RTL/LTR Adaptability** | `0` | `0` | `0` | `1` | `0` | `N/A` | `N/A` | `0%` | `Confirmed (E1)` |
| **Visual Hierarchy / Affordance / States** | `—` | `—` | `—` | `—` | `—` | `Not Tested` | `Not Tested` | `Not Tested` | `Pending Execution` |
| **Color Accessibility (`E4` — `check_contrast.py`)** | *5 أزواج لونية مفحوصة بالأداة (`PASS`)* | — | — | — | — | — | — | — | `Independent Tooling Verification` *(خارج `TP/FP/FN/TN`)* |
