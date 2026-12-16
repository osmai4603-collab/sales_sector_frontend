# إرشادات المنصات لتطبيق مبادئ التصميم (Platform Guidelines)

> تُستخدم هذه الإرشادات لتكييف التدقيق مع المنصة الفعلية للمشروع، والتمييز بين معايير الويب (`WCAG 2.2`) وتطبيقات غير الويب (`WCAG2ICT` + إرشادات المنصة).

---

## 1. جدول التمييز المرجعي حسب المنصة (Platform Scope & Target Size)

| البيئة / المنصة | المرجع الأساسي للإتاحة البصرية | مرجع حجم أهداف التفاعل (Target Size) وقيوده |
| :--- | :--- | :--- |
| **Web (HTML/CSS)** | `W3C WCAG 2.2` *(معيار تقني؛ يصبح إلزاميًا عند تبنّيه تنظيميًا أو تعاقديًا أو في متطلبات المنتج)* | `WCAG 2.5.8`: **`24×24 CSS px`** كحد أدنى — **ليس شرط حجم مطلقًا وحده**؛ يشمل استثناءات رسمية منها **المسافة الكافية بين الأهداف الصغيرة (`Spacing`)** و**البديل المكافئ (`Equivalent`)**. |
| **Flutter** | `WCAG2ICT` *(وثيقة إرشادية تفسيرية وليست معيار مطابقة مستقلًا)* + وثائق `Flutter Accessibility` + `Material Design 3` | إرشادات Flutter الرسمية: **`48×48 logical pixels`**، مع مراعاة المنصة المستهدفة عند البناء متعدد المنصات (Android / iOS / Web / Desktop). |
| **Android (Native)** | `WCAG2ICT` *(إرشادي)* + `Material Design 3` | إرشادات Android: **`48×48 dp`**. |
| **Apple (iOS / iPadOS / macOS)** | `WCAG2ICT` *(إرشادي)* + `Apple HIG` | إرشادات Apple HIG: **`44×44 pt`** (على الشاشات اللمسية). |

---

## 2. قواعد الانطباق في التطبيقات غير الويب (`WCAG2ICT Applicability`)

عند فحص تطبيقات أصلية (مثل Flutter أو iOS أو Android)، يجب إسناد حالة انطباق صريحة لكل معيار (`Applicable` / `Conditional` / `Not Applicable`) مع توثيق السبب:

- **`1.4.12 Text Spacing` (`Conditional`):** وفق `WCAG2ICT`، ينطبق هذا المعيار فقط على البرامج التي تستخدم لغات توصيف (`Markup Languages`) وتسمح للمستخدم بتغيير خصائص تباعد النص. **لا يُفرض آليًا** على تطبيقات Flutter الأصلية ما لم يتحقق الشرط.
- **`1.4.4 Resize Text` (`Conditional`):** توضح `WCAG2ICT` أن بعض المنصات الأصلية قد لا تتيح تكبير جميع أنواع النصوص إلى `200%`؛ لذا تُراعى قدرات المنصة الفعلية (`TextScaler` في Flutter، `Dynamic Type` في iOS) مع الحفاظ على المحتوى والوظائف.
- **`3.2.3 Consistent Navigation` & `3.2.4 Consistent Identification` (`Internal Consistency` مقابل `WCAG Conformance`):** صُمّما في WCAG لمجموعات صفحات الويب، وانطباقهما المعياري على مجموعات البرامج في `WCAG2ICT` نادر جدًا. داخل التطبيق الواحد، تُسجّل الاختلافات كـ **`Internal Design Consistency Finding`** (Layer 2 / NN/g #4)، ولا تُصنّف تلقائيًا كمخالفة مطابقة WCAG.

---

## 3. Flutter (Material Design 3 / Cupertino)

- **النظام المركزي والرموز:** استخدام `Theme.of(context).colorScheme` و`textTheme` ورموز المسافات/الزوايا بدل القيم الصلبة المكررة.
- **المحاذاة ودعم RTL/LTR:** استخدام `EdgeInsetsDirectional` و`AlignmentDirectional` و`BorderRadiusDirectional` و`TextAlign.start` بدل `left/right` الصريحة، وضبط `matchTextDirection` للأيقونات الاتجاهية.
- **التكيف والحالات والإتاحة:** استخدام `LayoutBuilder` / `MediaQuery` / `Expanded` / `Flexible` لمنع `RenderFlex overflow` عند تغيّر `TextScaler` أو حجم الشاشة، وفحص `WidgetStateProperty` وحالات الشاشة (`Empty` / `Error` / `Loading`) وأهداف اللمس (`48×48 logical pixels`).

---

## 4. الويب (HTML / CSS / Design Systems)

- **الرموز والشبكة:** استخدام CSS Custom Properties (`--spacing-*`, `--radius-*`, `--color-*`) والخصائص المنطقية (`margin-inline-start`, `padding-inline-end`, `text-align: start`).
- **الإتاحة البصرية والتفاعلية (`WCAG 2.2`):** فحص `2.4.7 Focus Visible`، و`2.4.11 Focus Not Obscured`، و`1.4.4 Resize Text (200%)`، و`1.4.10 Reflow (320 CSS px)`، و`1.4.12 Text Spacing`، و`2.5.8 Target Size (24×24 CSS px مع الاستثناءات)`.

---

## 5. منصات Apple (iOS / iPadOS / macOS — Apple HIG)

- **المناطق الآمنة والتخطيط:** احترام `Safe Area` والهوامش القياسية وبدء القراءة من الحافة البادئة (`Leading Edge`).
- **الهرمية والإزاحة والكشف التدريجي:** استخدام `Indentation` للدلالة على التبعية، ومحاذاة العناصر المتكافئة، وتطبيق `Progressive Disclosure` حسب المهمة.
- **التكيف:** دعم `Dynamic Type` والألوان الدلالية للنظام وأهداف اللمس (`44×44 pt`).
