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

## 2. سجل المراجع الرسمية المعتمدة وحوكمة التحديث

> **سياسة المراجعة الدورية (`Reference Registry Governance`):** يُراجع هذا السجل كل **6 أشهر** للمعايير التقنية (`WCAG` / `WCAG2ICT`) وعند كل تحديث رئيسي لأنظمة المنصات (`Material 3` / `Apple HIG` / `Flutter`). **آخر تحقق شامل:** `2026-12-17` — **الموعد القادم للمراجعة:** `2027-06-17`.

| المرجع | الجهة الناشرة | الرابط الرسمي | الإصدار / الحالة | آخر تحقق | الموضوع المدعوم |
| :--- | :--- | :--- | :--- | :--- |
| **WCAG 2.2** | W3C | <https://www.w3.org/TR/WCAG22/> | Recommendation (Technical Standard) | `2026-12-17` | المرجع المعياري التقني لإتاحة الويب |
| **WCAG2ICT** | W3C | <https://www.w3.org/TR/wcag2ict/> | W3C Group Note (11 Dec 2025 — Guidance) | `2026-12-17` | تفسير تطبيق WCAG على البرامج والوثائق غير الويب |
| **SC 1.4.1 Use of Color** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html> | Level A | `2026-12-17` | عدم الاعتماد على اللون وحده لنقل المعلومات |
| **SC 1.4.3 Contrast (Minimum)** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html> | Level AA | `2026-12-17` | `4.5:1` للنصوص العادية، `3.0:1` للنصوص الكبيرة |
| **SC 1.4.4 Resize Text** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/resize-text.html> | Level AA | `2026-12-17` | تكبير النص حتى `200%` (في التطبيقات الأصلية: يراعي قدرات المنصة وفق WCAG2ICT) |
| **SC 1.4.10 Reflow** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/reflow.html> | Level AA | `2026-12-17` | إعادة تدفق المحتوى (`320 CSS px` عرض للتمرير الرأسي، `256 CSS px` ارتفاع للتمرير الأفقي، مع استثناءات التخطيط ثنائي الأبعاد وتفسير `WCAG2ICT`: في التطبيقات الأصلية التي لا تتيح ضبط النافذة عند `320px` يُختبر أقرب عرض ضيق متاح على المنصة) |
| **SC 1.4.11 Non-text Contrast** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html> | Level AA | `2026-12-17` | `3.0:1` للمعلومات المرئية الضرورية للتعرف على مكونات الواجهة وحالاتها والرسومات |
| **SC 1.4.12 Text Spacing** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/text-spacing.html> | Level AA | `2026-12-17` | تحمل تباعد النص (في غير الويب: مشروط بلغات التوصيف Markup وقدرة المستخدم على تعديل التباعد) |
| **SC 2.4.7 Focus Visible** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/focus-visible.html> | Level AA | `2026-12-17` | وضوح مؤشر التركيز البصري عند التنقل بلوحة المفاتيح |
| **SC 2.4.11 Focus Not Obscured (Minimum)** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-minimum.html> | Level AA | `2026-12-17` | ألا يكون العنصر المركّز عليه مخفيًا بالكامل بسبب أي محتوى أنشأته الواجهة (ينطبق على الويب وغير الويب عند وجود Keyboard Focus) |
| **SC 2.5.5 Target Size (Enhanced)** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced.html> | Level AAA | `2026-12-17` | `44×44 CSS px` (مُدرج للتمييز عن `2.5.8` ومنع الخلط عند ذكر `44×44` في وثائق Flutter) |
| **SC 2.5.8 Target Size (Minimum)** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html> | Level AA | `2026-12-17` | `24×24 CSS px` في الويب، وينطبق أيضًا على غير الويب عبر `WCAG2ICT` (مع الاستثناءات واستبدال المصطلحات بمصطلحات المنصة) |
| **SC 3.2.3 Consistent Navigation** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/consistent-navigation.html> | Level AA | `2026-12-17` | ثبات الترتيب النسبي لآليات التنقل المتكررة عبر صفحات الويب (ممارسة داخلية في التطبيق الواحد) |
| **SC 3.2.4 Consistent Identification** | W3C | <https://www.w3.org/WAI/WCAG22/Understanding/consistent-identification.html> | Level AA | `2026-12-17` | التعريف المتسق للمكونات ذات الوظيفة نفسها عبر صفحات الويب (ممارسة داخلية في التطبيق الواحد) |
| **10 Usability Heuristics (#4)** | Nielsen Norman Group (NN/g) | <https://www.nngroup.com/articles/ten-usability-heuristics/> | Guideline | `2026-12-17` | الاتساق الداخلي والخارجي والالتزام بأعراف المنصة والصناعة |
| **Proximity Principle in Visual Design** | Nielsen Norman Group (NN/g) | <https://www.nngroup.com/articles/gestalt-proximity/> | Guideline | `2026-12-17` | التجميع المكاني، المسافات البيضاء، وإزالة الالتباس في العلاقات |
| **Visual Hierarchy in UX** | Nielsen Norman Group (NN/g) | <https://www.nngroup.com/articles/visual-hierarchy-ux-definition/> | Guideline | `2026-12-17` | توجيه الانتباه حسب الأهمية عبر الحجم والتباين والتجميع |
| **Material Design 3 — Layout & Tokens** | Google | <https://m3.material.io/foundations/layout/understanding-layout/> و <https://m3.material.io/foundations/design-tokens/> | Design System (M3) | `2026-12-17` | الشبكات المرنة، `Keylines`، الأدوار الدلالية، و`Design Tokens` |
| **Flutter Accessibility & Testing** | Google (Flutter) | <https://docs.flutter.dev/ui/accessibility/ui-design-and-styling> و <https://docs.flutter.dev/ui/accessibility/accessibility-testing> | Platform Docs | `2026-12-17` | إتاحة التصميم في Flutter (توصيات المنصة المستهدفة: `Android 48×48 dp`، `iOS 44×44 pt`) و`Accessibility Guideline API` |
| **Apple HIG — Layout** | Apple | <https://developer.apple.com/design/human-interface-guidelines/layout> | Platform Guideline | `2026-12-17` | التكيف، المناطق الآمنة، القراءة من البداية، الإزاحة، والكشف التدريجي |
| **Apple HIG — Accessibility (Mobility)** | Apple | <https://developer.apple.com/design/human-interface-guidelines/accessibility> | Platform Guideline | `2026-12-17` | أحجام عناصر التحكم: `iOS/iPadOS` (`44×44 pt` افتراضي، `28×28 pt` أدنى)، `macOS` (`28×28 pt` افتراضي، `20×20 pt` أدنى) |
| **C.R.A.P. Principles** | Robin Williams (UW–Madison) | <https://designlab.wisc.edu/resources/design-tips-and-tricks/crap-principles/> | Foundational Principle | `2026-12-17` | المبادئ الأربعة: Contrast, Repetition, Alignment, Proximity |

---

## 3. عقد التكامل الموثق مع `color-contrast-auditor` *(Verified Contract Specification — `^1.0.0`)*

- **حالة العقد:** هذا العقد **موثق بمخطط JSON رسمي** ([contrast-contract.schema.json](contrast-contract.schema.json)) ومُختبر عمليًا عبر الجسر البرمجي `scripts/check_contrast_bridge.py` المتكامل مع `color-contrast-auditor/scripts/check_contrast.py` (`v1.0.0`).
- **توزيع المسؤوليات:** تتولى `ui-design-principles-auditor` **التباين البصري (Visual Contrast)**، وتُحال قياسات **التباين اللوني (Color Contrast Compliance)** إلى `color-contrast-auditor`.

### 3.1 مخطط المدخلات والمخرجات المعتمد (`Verified I/O Contract`)

> **ملاحظة:** يُتحقق من صحة كل طلب واستجابة آليًا وفق [contrast-contract.schema.json](contrast-contract.schema.json) مع دعم البنى الفرعية `alpha_stack` و`gradient_spec` و`image_region`:

```json
{
  "request": {
    "target_id": "string (e.g., UID-CTR-001)",
    "foreground": "#RRGGBB | 0xAARRGGBB",
    "background": {
      "type": "solid | alpha_stack | gradient | image",
      "solid_color": "#RRGGBB | null",
      "layers": [
        { "color": "#RRGGBB | 0xAARRGGBB", "opacity": "0.0..1.0" }
      ],
      "gradient_spec": {
        "gradient_type": "linear | radial | sweep",
        "stops": [{ "offset": "0.0..1.0", "color": "#RRGGBB | 0xAARRGGBB" }],
        "text_bounding_box": "normalized_or_px_rect",
        "interpolated_worst_color": "#RRGGBB"
      },
      "image_region": {
        "source_ref": "string",
        "bounding_box": "normalized_or_px_rect",
        "sampled_worst_color": "#RRGGBB"
      },
      "sampling_method": "exact_code | worst_region_composite | pixel_sample",
      "sampling_limitations": "string"
    },
    "element_role": "normal_text | large_text | ui_component | graphical_object",
    "typography": {
      "font_size": "number | null",
      "unit": "pt | px | dp | sp | null",
      "display_context": "web | flutter | android | ios | macos",
      "is_bold": "boolean | null",
      "is_large_text": "boolean | null (per WCAG 2.2 definition)"
    }
  },
  "response": {
    "status": "pass | fail | error",
    "contrast_ratio": "number (e.g., 4.62) | null",
    "success_criteria": {
      "SC_1_4_3_contrast_minimum": "pass | fail | not_applicable",
      "SC_1_4_11_non_text_contrast": "pass | fail | not_applicable"
    },
    "suggested_alternative": "#RRGGBB | null",
    "evidence_type": "E4",
    "tool_version": "string",
    "error_code": "null | E_UNAVAILABLE | E_VERSION_MISMATCH | E_DYNAMIC_BG | E_GRADIENT_UNBOUNDED"
  }
}
```

### 3.2 قواعد التدرجات والصور والشفافية (Gradients, Images & Alpha)

- **Alpha / Opacity:** تُدمج الشفافية رياضيًا (`Alpha Compositing`) فوق الخلفية الفعلية قبل الحساب.
- **Gradients:** فحص نقاط التوقف (`Stops`) وحدها **غير كافٍ** لأن اللون الوسيط الناتج عن مزج التدرج قد يكون أقل تباينًا من نقاط التوقف نفسها. يجب: (1) حساب الخلفية المركبة فعليًا عبر التدرج بين نقاطه، (2) تقييم أسوأ تباين في **المساحة الفعلية التي يظهر فيها النص** (`text_bounding_box`) مع تجاهل أي `interpolated_worst_color` يقع خارج هذا النطاق، و(3) توثيق طريقة أخذ العينات وحدودها. التدرجات من نوع `linear` تُحلّ عبر الاستيفاء أحادي البعد، أما `radial` و`sweep` فتُرجع `E_GRADIENT_UNBOUNDED` لافتقارها للهندسة ثنائية الأبعاد وتُحال إلى التحقق التشغيلي (`E3 + E4`).
- **توافق الدور والطباعة (`Large Text`):** عند توفر `font_size` و`unit` قابلين للقياس، يُحكم تصنيف النص الكبير رياضيًا وفق حدود WCAG (`18pt` / `24px|dp|sp` عادي، `14pt` / `18.67px|dp|sp` عريض) ويُرفض أي تعارض مع `element_role: "large_text"` برمز `E_INVALID_REQUEST`.
- **Images:** تقييم مناطق الصورة الواقعة مباشرةً خلف النص أو المكون مع توثيق طريقة أخذ العينات وحدود الضغط/الانعكاس (`E2`/`E3`).
- **حدود الصور مقابل الكود:** القيم المستخرجة من الكود (`E1`) دقيقة حسابيًا؛ أما القيم الملتقطة من لقطات الشاشة (`E2`) فتتأثر بالضغط وتنعيم الحواف (`Anti-aliasing`).

### 3.3 حالات فشل التكامل (`error_code` & Fallback)

- **`E_UNAVAILABLE` / `E_VERSION_MISMATCH`:** عدم توفر المهارة أو اختلاف الإصدار الرئيسي (`>=2.0.0`) -> يُمنع التخمين الذهني، ويُسجّل الزوج في `Verification Requirements` كـ `Needs Verification`.
- **`E_DYNAMIC_BG` / `E_GRADIENT_UNBOUNDED`:** تعذر تحديد الخلفية الفعلية من الكود الساكن -> يُطلب تحقق تشغيلي `E3` + `E4` في `Verification Requirements`.
