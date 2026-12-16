# سجل المراجع الرسمية وعقد التكامل (Standards & References Registry)

> يضمن هذا الملف استقلالية حزمة مهارة `ui-design-principles-auditor` وقابلية التحقق من كل مرجع، مع ضبط نطاق التطبيق وحالة الانطباق (`Applicability`) بين الويب والتطبيقات الأصلية.

---

## 1. تصنيف المرجعيات حسب الطبيعة ومستوى الإلزام

| الفئة | الطبيعة ومستوى الإلزام | أمثلة في هذه المهارة |
| :--- | :--- | :--- |
| **معيار تقني قابل للاختبار (Testable Technical Standard)** | W3C Recommendation للويب يتضمن معايير نجاح قابلة للاختبار. يكون الامتثال **إلزاميًا** فقط عندما تتبناه اللوائح أو التشريعات أو العقود أو متطلبات المنتج المعمول بها. | W3C WCAG 2.2 (`1.4.1`, `1.4.3`, `1.4.4`, `1.4.10`, `1.4.11`, `1.4.12`, `2.4.7`, `2.4.11`, `2.5.8`, `3.2.3`, `3.2.4`) |
| **وثيقة إرشادية تفسيرية غير ويب (Non-Web Guidance)** | W3C Group Note (بتاريخ 11 ديسمبر 2025) تشرح كيفية تفسير WCAG للبرامج والوثائق غير الويب؛ **ليست معيار مطابقة مستقلًا أو متطلبًا معياريًا إلزاميًا**. | W3C WCAG2ICT |
| **إرشادات/استدلالات تجربة المستخدم (UX Heuristics & Guidelines)** | قواعد استدلالية مبنية على أبحاث سلوك المستخدم؛ تُفسَّر ضمن سياق الشاشة. | Nielsen Norman Group (NN/g): Heuristic #4, Gestalt Proximity, Visual Hierarchy |
| **نظام تصميم / إرشادات منصة (Design System / Platform Guideline)** | قواعد خاصة بمنظومة أو منصة مستهدفة؛ تُطبَّق وفق المنصة المعتمدة في المشروع. | Google Material Design 3, Flutter Accessibility Docs, Apple HIG |
| **مبادئ تصميم تأسيسية (Foundational Design Principles)** | إطار مفاهيمي تعليمي لتنظيم العناصر البصرية؛ لا يُعد معيارًا رقميًا مستقلًا. | Robin Williams — *The Non-Designer’s Design Book* (C.R.A.P.) |

---

## 2. سجل المراجع الرسمية المعتمدة

| المرجع | الجهة الناشرة | الرابط الرسمي | الإصدار / الحالة | الموضوع المدعوم |
| :--- | :--- | :--- | :--- | :--- |
| **WCAG 2.2** | W3C | <https://www.w3.org/TR/WCAG22/> | Recommendation (Technical Standard) | المرجع المعياري التقني لإتاحة الويب |
| **WCAG2ICT** | W3C | <https://www.w3.org/TR/wcag2ict/> | W3C Group Note (11 Dec 2025 — Guidance) | تفسير تطبيق WCAG على البرامج والوثائق غير الويب |
| **SC 1.4.1 Use of Color** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html> | Level A | عدم الاعتماد على اللون وحده لنقل المعلومات |
| **SC 1.4.3 Contrast (Minimum)** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html> | Level AA | `4.5:1` للنصوص العادية، `3.0:1` للنصوص الكبيرة |
| **SC 1.4.4 Resize Text** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/resize-text.html> | Level AA | تكبير النص حتى `200%` (في التطبيقات الأصلية: يراعي قدرات المنصة وفق WCAG2ICT) |
| **SC 1.4.10 Reflow** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/reflow.html> | Level AA | إعادة تدفق المحتوى (مثل `320 CSS px` للتمرير الرأسي) دون تمرير أفقي إضافي |
| **SC 1.4.11 Non-text Contrast** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html> | Level AA | `3.0:1` للمعلومات المرئية الضرورية للتعرف على مكونات الواجهة وحالاتها والرسومات |
| **SC 1.4.12 Text Spacing** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/text-spacing.html> | Level AA | تحمل تباعد النص (في غير الويب: مشروط بلغات التوصيف Markup وقدرة المستخدم على تعديل التباعد) |
| **SC 2.4.7 Focus Visible** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/focus-visible.html> | Level AA | وضوح مؤشر التركيز البصري عند التنقل بلوحة المفاتيح |
| **SC 2.4.11 Focus Not Obscured (Minimum)** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-minimum.html> | Level AA | ألا يكون العنصر المركّز عليه مخفيًا بالكامل خلف محتوى أنشأته الواجهة |
| **SC 2.5.8 Target Size (Minimum)** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html> | Level AA | `24×24 CSS px` في الويب مع الاستثناءات (مثل Spacing الكافي والبديل المكافئ) |
| **SC 3.2.3 Consistent Navigation** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/consistent-navigation.html> | Level AA | ثبات الترتيب النسبي لآليات التنقل المتكررة عبر صفحات الويب (ممارسة داخلية في التطبيق الواحد) |
| **SC 3.2.4 Consistent Identification** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/consistent-identification.html> | Level AA | التعريف المتسق للمكونات ذات الوظيفة نفسها عبر صفحات الويب (ممارسة داخلية في التطبيق الواحد) |
| **10 Usability Heuristics (#4)** | Nielsen Norman Group (NN/g) | <https://www.nngroup.com/articles/ten-usability-heuristics/> | Guideline | الاتساق الداخلي والخارجي والالتزام بأعراف المنصة والصناعة |
| **Proximity Principle in Visual Design** | Nielsen Norman Group (NN/g) | <https://www.nngroup.com/articles/gestalt-proximity/> | Guideline | التجميع المكاني، المسافات البيضاء، وإزالة الالتباس في العلاقات |
| **Visual Hierarchy in UX** | Nielsen Norman Group (NN/g) | <https://www.nngroup.com/articles/visual-hierarchy-ux-definition/> | Guideline | توجيه الانتباه حسب الأهمية عبر الحجم والتباين والتجميع |
| **Material Design 3 — Layout & Tokens** | Google | <https://m3.material.io/foundations/layout/understanding-layout/> و <https://m3.material.io/foundations/design-tokens/> | Design System (M3) | الشبكات المرنة، `Keylines`، الأدوار الدلالية، و`Design Tokens` |
| **Flutter Accessibility & Testing** | Google (Flutter) | <https://docs.flutter.dev/ui/accessibility/ui-design-and-styling> و <https://docs.flutter.dev/ui/accessibility/accessibility-testing> | Platform Docs | إتاحة التصميم في Flutter (`48×48 logical px`) واختبارات التباين والأهداف |
| **Apple HIG — Layout** | Apple | <https://developer.apple.com/design/human-interface-guidelines/layout> | Platform Guideline | التكيف، المناطق الآمنة، القراءة من البداية، الإزاحة، والكشف التدريجي (`44×44 pt`) |
| **C.R.A.P. Principles** | Robin Williams (UW–Madison) | <https://designlab.wisc.edu/resources/design-tips-and-tricks/crap-principles/> | Foundational Principle | المبادئ الأربعة: Contrast, Repetition, Alignment, Proximity |

---

## 3. عقد التكامل المنظم مع مهارة `color-contrast-auditor` (`^1.0.0`)

- **نطاق التوافق (Semantic Versioning):** متوافق مع `color-contrast-auditor` ضمن النطاق **`^1.0.0`** (`>=1.0.0 <2.0.0`).
- **توزيع المسؤوليات:** تتولى `ui-design-principles-auditor` **التباين البصري (Visual Contrast)**، وتُحال قياسات **التباين اللوني (Color Contrast Compliance)** إلى `color-contrast-auditor`.

### 3.1 مخطط المدخلات والمخرجات (Structured I/O Schema)

```json
{
  "request": {
    "target_id": "string (e.g., UID-CTR-001)",
    "foreground": "#RRGGBB | 0xAARRGGBB",
    "background": {
      "type": "solid | alpha_stack | gradient | image",
      "value": "#RRGGBB | [layers] | gradient_spec | image_region",
      "sampling_method": "exact_code | worst_region_composite | pixel_sample",
      "sampling_limitations": "string"
    },
    "element_role": "normal_text | large_text | ui_component | graphical_object",
    "font_size_pt": "number | null",
    "is_bold": "boolean | null"
  },
  "response": {
    "status": "pass | fail | error",
    "contrast_ratio": "number (e.g., 4.62) | null",
    "wcag_levels": { "AA": "pass|fail", "AAA": "pass|fail", "non_text_3_1": "pass|fail" },
    "suggested_alternative": "#RRGGBB | null",
    "evidence_type": "E4",
    "tool_version": "string",
    "error_code": "null | E_UNAVAILABLE | E_VERSION_MISMATCH | E_DYNAMIC_BG | E_GRADIENT_UNBOUNDED"
  }
}
```

### 3.2 قواعد التدرجات والصور والشفافية (Gradients, Images & Alpha)
- **Alpha / Opacity:** تُدمج الشفافية رياضيًا (`Alpha Compositing`) فوق الخلفية الفعلية قبل الحساب.
- **Gradients:** فحص نقاط التوقف (`Stops`) وحدها **غير كافٍ** لأن اللون الوسيط الناتج عن مزج التدرج قد يكون أقل تباينًا من نقاط التوقف نفسها. يجب: (1) حساب الخلفية المركبة فعليًا عبر التدرج بين نقاطه، (2) تقييم أسوأ تباين في **المساحة الفعلية التي يظهر فيها النص**، و(3) توثيق طريقة أخذ العينات وحدودها.
- **Images:** تقييم مناطق الصورة الواقعة مباشرةً خلف النص أو المكون مع توثيق طريقة أخذ العينات وحدود الضغط/الانعكاس (`E2`/`E3`).
- **حدود الصور مقابل الكود:** القيم المستخرجة من الكود (`E1`) دقيقة حسابيًا؛ أما القيم الملتقطة من لقطات الشاشة (`E2`) فتتأثر بالضغط وتنعيم الحواف (`Anti-aliasing`).

### 3.3 حالات فشل التكامل (`error_code` & Fallback)
- **`E_UNAVAILABLE` / `E_VERSION_MISMATCH`:** عدم توفر المهارة أو اختلاف الإصدار الرئيسي (`>=2.0.0`) -> يُمنع التخمين الذهني، ويُسجّل الزوج في `Verification Requirements` كـ `Needs Verification`.
- **`E_DYNAMIC_BG` / `E_GRADIENT_UNBOUNDED`:** تعذر تحديد الخلفية الفعلية من الكود الساكن -> يُطلب تحقق تشغيلي `E3` + `E4` في `Verification Requirements`.
