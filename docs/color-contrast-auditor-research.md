# بحث مرجعي: معايير وأدوات تدقيق تباين الألوان (Color Contrast Auditing)

> **الغرض:** توثيق نتائج البحث المرجعي من المصادر الرسمية الموثوقة حول معايير تباين الألوان، الصيغ الرياضية المعتمدة، الفروق بين WCAG 2.x وWCAG 3.0 (APCA)، وإرشادات الأنظمة والمنصات (Material Design 3، Flutter، MDN، Apple HIG)؛ ليكون الأساس العلمي والهندسي لبناء مهارة `color-contrast-auditor`.

---

## 1. معايير W3C WCAG 2.2 الرسمية لتباين الألوان

تُعد إرشادات إتاحة محتوى الويب **WCAG 2.2** الصادرة عن رابطة الشبكة العالمية (**W3C**) المعيار الدولي المعتمد قانونيًا وتقنيًا لتقييم التباين البصري ضمن المبدأ الأول (**Perceivable**) وتحديدًا الإرشاد **1.4 Distinguishable**.

### 1.1 معايير النجاح الأساسية (Success Criteria)

| المعيار | المستوى | النطاق والمكوّنات المشمولة | الحد الأدنى المطلوب |
| :--- | :---: | :--- | :--- |
| **1.4.1 Use of Color** | **A** | استخدام اللون لنقل المعلومات أو تمييز العناصر | عدم الاعتماد على اللون **وحده** (يجب إقرانه بنص، أيقونة، تسطير، نمط، أو فارق إضاءة واضح). |
| **1.4.3 Contrast (Minimum)** | **AA** | النصوص العادية وصور النصوص | **4.5:1** على الأقل. |
| **1.4.3 Contrast (Minimum)** | **AA** | النصوص الكبيرة (Large Text) وصورها | **3.0:1** على الأقل. |
| **1.4.6 Contrast (Enhanced)** | **AAA** | النصوص العادية وصور النصوص | **7.0:1** على الأقل. |
| **1.4.6 Contrast (Enhanced)** | **AAA** | النصوص الكبيرة (Large Text) وصورها | **4.5:1** على الأقل. |
| **1.4.11 Non-text Contrast** | **AA** | مكونات واجهة المستخدم (حدود الحقول، الأزرار، حالات التركيز/التحديد) والرسوميات الدلالية (الأيقونات، المخططات البيانية) | **3.0:1** على الأقل مقارنةً بالألوان المجاورة. |

### 1.2 تعريف النص الكبير (Large Text)

وفقًا لتعريف W3C WCAG:

- **النص العادي (Regular):** حجم `18pt` فأكبر (يعادل تقريبًا `24px` في CSS/الشاشات القياسية).
- **النص العريض (Bold):** حجم `14pt` فأكبر (يعادل تقريبًا `18.66px` أو `18.67px`).

### 1.3 الاستثناءات الرسمية في WCAG 2.2

- **العناصر غير النشطة (Inactive / Disabled Components):** الأزرار والحقول المعطّلة غير القابلة للتفاعل مستثناة من متطلبات التباين في `1.4.3` و`1.4.11`.
- **النصوص الزخرفية أو العرضية (Incidental):** النصوص الزخرفية البحتة، أو غير المرئية، أو التي تشكل جزءًا من صورة تحتوي على محتوى بصري أهم.
- **الشعارات (Logotypes):** النصوص التي تشكل جزءًا من شعار أو اسم علامة تجارية.
- **الأنماط الافتراضية للمتصفح/النظام (User Agent Default):** إذا لم يقم المطوّر بتخصيص مظهر العنصر وتولّى المتصفح/النظام رسمه بالكامل.
- **الرسوميات الجوهرية (Essential):** الصور الفوتوغرافية، الخرائط الحرارية (Heatmaps)، أو الأعلام التي يؤدي تغيير ألوانها إلى تغيير معناها الجوهري.

---

## 2. الصيغ الرياضية المعتمدة لحساب التباين (WCAG 2.x)

تعتمد WCAG 2.x على فضاء الألوان **sRGB** لحساب **الإضاءة النسبية (Relative Luminance)** ثم **نسبة التباين (Contrast Ratio)**.

### 2.1 حساب الإضاءة النسبية ($L$)

لكل قناة لونية 8-بت ($R_{8bit}, G_{8bit}, B_{8bit}$ ضمن النطاق `0..255`):

1. **التطبيع إلى النطاق `0..1`:**
   $$C_{sRGB} = \frac{C_{8bit}}{255}$$

2. **تصحيح غاما (Linearization):**
   - إذا كان $C_{sRGB} \le 0.04045$:
     $$C = \frac{C_{sRGB}}{12.92}$$
   - إذا كان $C_{sRGB} > 0.04045$:
     $$C = \left(\frac{C_{sRGB} + 0.055}{1.055}\right)^{2.4}$$

   > **ملاحظة مرجعية:** القيمة الحدية `0.04045` هي القيمة المحدّثة رسميًا عبر تصحيحات W3C (Errata) بدلًا من القيمة القديمة `0.03928`.

3. **معادلة الإضاءة النسبية:**
   $$L = 0.2126 \times R + 0.7152 \times G + 0.0722 \times B$$

### 2.2 حساب نسبة التباين (Contrast Ratio)

$$\text{Contrast Ratio} = \frac{L_1 + 0.05}{L_2 + 0.05}$$
حيث:

- $L_1$: الإضاءة النسبية للون **الأفتح**.
- $L_2$: الإضاءة النسبية للون **الأغمق**.
- تتراوح النتيجة بين `1:1` (تطابق تام) و`21:1` (أبيض على أسود أو العكس).

### 2.3 الألوان شبه الشفافة (Alpha Compositing)

عند استخدام لون أمامي شفاف (مثل `Color.withValues(alpha: ...)` أو `rgba(...)`) فوق خلفية معروفة، لا يصح فحص اللون الخام قبل دمجه؛ بل يجب حساب اللون الناتج بالتركيب الخطي (Alpha Blending) فوق الخلفية أولًا:
$$C_{out} = \alpha \cdot C_{fg} + (1 - \alpha) \cdot C_{bg}$$
ثم يُحسب التباين بين $C_{out}$ ولون الخلفية $C_{bg}$.

---

## 3. التباين الإدراكي الحديث: WCAG 3.0 وAPCA

تعمل مجموعة عمل إرشادات إتاحة الوصول في W3C (**AGWG**) على مسودة **WCAG 3.0**، وقد برزت ضمنها خوارزمية **APCA (Accessible Perceptual Contrast Algorithm)** التي طوّرها Andrew Somers لمعالجة قصور معادلات WCAG 2.x على الشاشات الحديثة ذاتية الإضاءة.

### 3.1 الفروق الجوهرية بين WCAG 2.x وAPCA

1. **التوحيد الإدراكي (Perceptual Uniformity):** إدراك العين البشرية للضوء غير خطي؛ تستخدم APCA نماذج مظهر اللون (مثل قانون Stevens الأسي) لمحاكاة الإدراك البشري الفعلي خاصة في الدرجات الداكنة.
2. **الوعي بالسياق (حجم الخط وسماكته):** تدمج APCA حجم الخط (Font Size) ووزنه (Font Weight) في التقييم؛ فالخطوط الرفيعة (`300`/`400`) تتطلب تباينًا أعلى من الخطوط السميكة (`700`).
3. **حساسية القطبية (Polarity Sensitivity):** تميّز APCA بين النص الداكن على خلفية فاتحة (Light Mode) والنص الفاتح على خلفية داكنة (Dark Mode)، على عكس WCAG 2.x التي تعطي النسبة نفسها في الحالتين.
4. **مقياس `Lc` (Lightness Contrast):** تقاس النتيجة بوحدة `Lc` (تقريبًا من `0` إلى `±108`) بدلًا من `4.5:1`.

### 3.2 الوضع الرسمي الحالي

- **WCAG 3.0** لا تزال **مسودة عمل غير معيارية (Non-normative Working Draft)**.
- **WCAG 2.1 / 2.2** هي المعيار الملزم قانونيًا وتنظيميًا عالميًا (مثل ADA، EAA، وEN 301 549).
- **التوصية العملية:** اعتماد **WCAG 2.2 (Level AA)** كحد أدنى إلزامي للنجاح، مع الاستفادة من مبادئ APCA كإرشاد إضافي متقدم خصوصًا في الوضع الداكن (Dark Mode) والخطوط الرفيعة.

---

## 4. إرشادات أنظمة التصميم والمنصات

### 4.1 Material Design 3 (M3)

يعتمد نظام **Material Design 3** معايير WCAG (`4.5:1` للنصوص الصغيرة، `3:1` للنصوص الكبيرة والرسوميات ومكونات الواجهة)، ويضيف آليات تصميمية وقائية:

- **أدوار الألوان (Color Roles & Pairing):** ربط كل سطح بلون المحتوى المقابل له (مثل `surface` مع `onSurface`، و`primary` مع `onPrimary`، و`primaryContainer` مع `onPrimaryContainer`) لضمان تحقق التباين خوارزميًا.
- **الألوان الديناميكية (Dynamic Color):** توليد لوحات لونية متكيفة تحافظ على نسب التباين بين النص والخلفية وبين الحاويات والخلفيات.
- **تباين الحاويات والتجميع (Clustering & Containers):** الحاجة إلى نسبة `3:1` بين لون حاوية الزر أو البطاقة وخلفيتها عند الاعتماد على الحاوية لتمييز الحدود التفاعلية.
- **استثناء الحالات المعطّلة:** العناصر المعطّلة (Disabled) مستثناة من الحد الأدنى للتباين.

### 4.2 Flutter Official Accessibility Guidelines (`docs.flutter.dev`)

تتبع Flutter معايير WCAG 2 وتوفّر واجهة برمجية مدمجة لاختبار التباين آليًا في اختبارات الويدجت (`flutter_test`):

- **`textContrastGuideline` (أو `MinimumTextContrastGuideline`):** تتحقق من توافق شجرة الويدجت مع نسب WCAG AA (`4.5:1` للنصوص العادية، `3:1` للنصوص الكبيرة).
- **`MinimumTextContrastGuidelineAAA`:** تفرض معايير WCAG AAA الأكثر صرامة (`7.0:1` / `4.5:1`).
- **أدوات الفحص التفاعلي الموصى بها رسميًا:**
  - **Android:** تطبيق *Accessibility Scanner*.
  - **iOS:** أداة *Xcode Accessibility Inspector*.
  - **Web:** تبويب *Elements -> Accessibility* و*Lighthouse* في *Chrome DevTools*.

### 4.3 MDN Web Docs — أخطاء شائعة في التصميم الحديث

تحذّر وثائق MDN وخبراء الإتاحة من أنماط تصميمية متكررة تفشل في `1.4.3` و`1.4.11`:

- **نصوص العناصر النائبة (Placeholder Text)** ذات اللون الرمادي الباهت جدًا داخل حقول الإدخال.
- **الحدود الرفيعة الباهتة (Hairline Borders)** حول حقول الإدخال أو البطاقات التفاعلية التي يقل تباينها عن `3:1`.
- **الأزرار الشفافة (Ghost Buttons)** أو أزرار الإجراءات الثانوية بدون خلفية أو حدود كافية التباين.
- **مؤشرات التركيز (Focus Rings)** غير الواضحة على خلفيات ملونة أو داكنة.

### 4.4 Apple Human Interface Guidelines (HIG)

تركّز إرشادات Apple على:

- استخدام **الألوان الدلالية للنظام (Semantic System Colors)** التي تتكيف تلقائيًا مع Light Mode وDark Mode.
- دعم ميزة **زيادة التباين (Increase Contrast)** بتوفير بدائل لونية ذات تمييز أعلى.
- الإشارة صراحةً إلى **WCAG** و**APCA** كمعيارين معتمدين لقياس التباين، واستخدام **Color Contrast Calculator** داخل Xcode Accessibility Inspector.
- عدم الاعتماد على اللون وحده في نقل الحالة أو المعنى (إقرانه بنص أو أيقونات/أشكال واضحة).

---

## 5. المصادر الرسمية المعتمدة

1. **W3C — Understanding WCAG 2.2: Contrast (Minimum) (SC 1.4.3):**
   <https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html>
2. **W3C — Understanding WCAG 2.2: Contrast (Enhanced) (SC 1.4.6):**
   <https://www.w3.org/WAI/WCAG22/Understanding/contrast-enhanced.html>
3. **W3C — Understanding WCAG 2.2: Non-text Contrast (SC 1.4.11):**
   <https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html>
4. **W3C — Understanding WCAG 2.2: Use of Color (SC 1.4.1):**
   <https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html>
5. **W3C — WCAG 2.2 Glossary: Relative Luminance & Contrast Ratio:**
   <https://www.w3.org/TR/WCAG22/#dfn-relative-luminance>
6. **W3C — WCAG 3.0 Working Draft & Visual Contrast (APCA):**
   <https://www.w3.org/TR/wcag-3.0/>
7. **Material Design 3 — Accessibility & Color System:**
   <https://m3.material.io/foundations/accessible-design/overview>
8. **Flutter Official Docs — Accessibility & `textContrastGuideline`:**
   <https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility>
9. **MDN Web Docs — Color Contrast:**
   <https://developer.mozilla.org/en-US/docs/Web/Accessibility/Understanding_WCAG/Perceivable/Color_contrast>
10. **Apple Human Interface Guidelines — Accessibility & Color:**
    <https://developer.apple.com/design/human-interface-guidelines/accessibility>
