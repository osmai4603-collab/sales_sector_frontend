# إرشادات المنصات لتطبيق مبادئ التصميم (Platform Guidelines)

> تُستخدم هذه الإرشادات لتكييف التدقيق مع المنصة الفعلية للمشروع، والتمييز بين معايير الويب (`WCAG 2.2`) وتطبيقات غير الويب (`WCAG2ICT` + توصيات المنصة المستهدفة).

---

## 1. جدول التمييز المرجعي حسب المنصة (Platform Scope & Target Size)

| البيئة / المنصة | المرجع الأساسي للإتاحة البصرية | الحد المعياري لأهداف التفاعل (`WCAG / WCAG2ICT 2.5.8`) | توصية المنصة التكميلية *(لا تغني عن 2.5.8)* |
| :--- | :--- | :--- | :--- |
| **Web (HTML/CSS)** | `W3C WCAG 2.2` *(معيار تقني؛ يصبح إلزاميًا عند تبنّيه تنظيميًا أو تعاقديًا أو في متطلبات المنتج)* | `WCAG 2.5.8`: **`24×24 CSS px`** كحد أدنى مع الاستثناءات (`Spacing`, `Equivalent`, إلخ) | إرشادات نظام التصميم الخاص بالويب |
| **Android (Native)** | `WCAG2ICT` *(وثيقة إرشادية تفسيرية)* + `Material Design 3` | **`WCAG2ICT 2.5.8`**: ينطبق مباشرةً على غير الويب باستبدال مصطلحات الويب بمصطلحات المنصة ونطاق المعيار واستثناءاته | توصية Android: **`48×48 dp`** |
| **Apple (iOS / iPadOS)** | `WCAG2ICT` *(إرشادي)* + `Apple HIG (Accessibility)` | **`WCAG2ICT 2.5.8`**: ينطبق مباشرةً وفق نطاق المعيار واستثناءاته | توصية Apple HIG: **`44×44 pt`** افتراضي (`28×28 pt` حد أدنى موصى به) |
| **Apple (macOS)** | `WCAG2ICT` *(إرشادي)* + `Apple HIG (Accessibility)` | **`WCAG2ICT 2.5.8`**: ينطبق مباشرةً وفق نطاق المعيار واستثناءاته | توصية Apple HIG: **`28×28 pt`** افتراضي (`20×20 pt` حد أدنى موصى به) |
| **Flutter Web** | `W3C WCAG 2.2` *(معيار تقني للويب)* + `Semantics Tree & DOM` | `WCAG 2.5.8`: **`24×24 CSS px`** كحد أدنى مع الاستثناءات | إرشادات تصميم الويب المعتمدة في المشروع |
| **Flutter Native Targets (`Android` / `iOS` / `macOS`)** | `WCAG2ICT` *(إرشادي)* + `Flutter Accessibility Guideline API` + توصية المنصة المستهدفة | **`WCAG2ICT 2.5.8`**: ينطبق وفق نطاق المعيار واستثناءاته *(مع التمييز بين `2.5.8: 24×24 CSS px` و`2.5.5 AAA: 44×44 CSS px`)* | توصية **المنصة المستهدفة** (`Android: 48×48 dp`، `iOS/iPadOS: 44×44 pt / 28×28 pt`، `macOS: 28×28 pt / 20×20 pt`) |

---

## 2. قواعد الانطباق في التطبيقات غير الويب (`WCAG2ICT Applicability`)

عند فحص تطبيقات أصلية (مثل Flutter أو iOS أو Android)، يجب إسناد حالة انطباق صريحة لكل معيار (`Applicable` / `Conditional` / `Not Applicable`) مع توثيق السبب:

- **`2.5.8 Target Size (Minimum)` (`Applicable`):** ينطبق مباشرةً في `WCAG2ICT` على البرامج غير الويب (باستبدال مصطلحات الويب بمصطلحات المنصة واستثناءات المعيار)، ولا تغني توصيات المنصة (`48×48 dp` / `44×44 pt`) عن التحقق من المعيار.
- **`2.4.11 Focus Not Obscured (Minimum)` (`Applicable` عند وجود Keyboard Focus):** ينطبق مباشرةً في `WCAG2ICT` على البرامج غير الويب كلما وجدت عناصر قابلة للوصول عبر تركيز لوحة المفاتيح (`Keyboard Focus`)، ويشمل **أي محتوى أنشأته الواجهة** (ليس المحتوى الثابت فقط).
- **`1.4.10 Reflow` (`Applicable` للويب / وفق `WCAG2ICT` لغير الويب):** يشمل حالتي التمرير الرأسي (`320 CSS px` عرض) والتمرير الأفقي (`256 CSS px` ارتفاع)، مع استثناءات المحتوى الذي يتطلب تخطيطًا ثنائي الأبعاد.
- **`1.4.12 Text Spacing` (`Conditional`):** وفق `WCAG2ICT`، ينطبق هذا المعيار فقط على البرامج التي تستخدم لغات توصيف (`Markup Languages`) وتسمح للمستخدم بتغيير خصائص تباعد النص. **لا يُفرض آليًا** على تطبيقات Flutter الأصلية ما لم يتحقق الشرط.
- **`1.4.4 Resize Text` (`Conditional`):** توضح `WCAG2ICT` أن بعض المنصات الأصلية قد لا تتيح تكبير جميع أنواع النصوص إلى `200%`؛ لذا تُراعى قدرات المنصة الفعلية (`TextScaler` في Flutter، `Dynamic Type` في iOS) مع الحفاظ على المحتوى والوظائف.
- **`3.2.3 Consistent Navigation` & `3.2.4 Consistent Identification` (`Internal Consistency` مقابل `WCAG Conformance`):** صُمّما في WCAG لمجموعات صفحات الويب، وانطباقهما المعياري على مجموعات البرامج في `WCAG2ICT` نادر جدًا. داخل التطبيق الواحد، تُسجّل الاختلافات كـ **`Internal Design Consistency Finding`** (Layer 2 / NN/g #4)، ولا تُصنّف تلقائيًا كمخالفة مطابقة WCAG.

---

## 3. Flutter (التمييز بين `Flutter Web` و`Flutter Native Targets`)

- **النظام المركزي والرموز:** استخدام `Theme.of(context).colorScheme` و`textTheme` ورموز المسافات/الزوايا بدل القيم الصلبة المكررة.
- **المحاذاة ودعم RTL/LTR:** استخدام `EdgeInsetsDirectional` و`AlignmentDirectional` و`BorderRadiusDirectional` و`TextAlign.start` بدل `left/right` الصريحة، وضبط `matchTextDirection` للأيقونات الاتجاهية.
- **الفصل في الإتاحة والاختبار:**
  - **`Flutter Web`:** يخضع لمعايير `WCAG 2.2` مباشرةً، ويُفحص عبر `Semantics Tree` و`DOM` في المتصفح (بما في ذلك `Reflow`, `Resize Text 200%`, و`Focus`).
  - **`Flutter Native Targets` (`Android` / `iOS` / `macOS`):** يخضع لتفسير `WCAG2ICT` مع توصيات المنصة المستهدفة؛ ويُفحص عبر `Flutter Accessibility Guideline API` الخاصة بـ Android وiOS (علمًا بأن تغطية هذه الـ APIs تختلف بين المنصات ولا تقدم تغطية موحدة تلقائيًا لجميع الأهداف).

---

## 4. الويب (HTML / CSS / Design Systems)

- **الرموز والشبكة:** استخدام CSS Custom Properties (`--spacing-*`, `--radius-*`, `--color-*`) والخصائص المنطقية (`margin-inline-start`, `padding-inline-end`, `text-align: start`).
- **الإتاحة البصرية والتفاعلية (`WCAG 2.2`):** فحص `2.4.7 Focus Visible`، و`2.4.11 Focus Not Obscured`، و`1.4.4 Resize Text (200%)`، و`1.4.10 Reflow (320 CSS px عرض / 256 CSS px ارتفاع)`، و`1.4.12 Text Spacing`، و`2.5.8 Target Size (24×24 CSS px مع الاستثناءات)`.

---

## 5. منصات Apple (iOS / iPadOS / macOS — Apple HIG)

- **المناطق الآمنة والتخطيط:** احترام `Safe Area` والهوامش القياسية وبدء القراءة من الحافة البادئة (`Leading Edge`).
- **الهرمية والإزاحة والكشف التدريجي:** استخدام `Indentation` للدلالة على التبعية، ومحاذاة العناصر المتكافئة، وتطبيق `Progressive Disclosure` حسب المهمة.
- **التكيف:** دعم `Dynamic Type` والألوان الدلالية للنظام، والتحقق من `WCAG2ICT 2.5.8` بالإضافة إلى توصيات Apple (`iOS/iPadOS: 44×44 pt` افتراضي / `28×28 pt` أدنى، و`macOS: 28×28 pt` افتراضي / `20×20 pt` أدنى).
