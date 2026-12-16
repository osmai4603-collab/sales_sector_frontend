# الخطة التنفيذية لأرشفة وتنظيم وثائق مجلد `docs/`

- **الحالة:** مسودة بانتظار الاعتماد (`Draft for Approval`)
- **تاريخ الإنشاء:** 2026-12-17
- **النطاق:** جميع الملفات داخل مجلد [`docs/`](../README.md) (82 ملفًا عند الحصر الأولي بتاريخ 2026-12-17)
- **المهارة المرجعية:** [`documentation-auditor-2.0`](../../.agent/skills/documentation-auditor-2.0/SKILL.md)
- **وضع التشغيل الافتراضي:** `Audit-Only` أولًا، ثم `Remediation` فقط بعد الاعتماد الصريح من المالك.

---

## 1. تحديد الدور المناسب للوكيل (Agent Role Selection)

استنادًا إلى القسم **1 (Role selection)** في [`SKILL.md`](../../.agent/skills/documentation-auditor-2.0/SKILL.md) الذي يجيز دمج الأدوار عند تداخل الجوانب، يعمل الوكيل بالدور المركّب التالي:

| الدور | التصنيف | نطاق التركيز والمسؤولية |
| --- | --- | --- |
| **`Documentation Governance Auditor`** | الدور الأساسي | تدقيق دورة الحياة (`Lifecycle`)، الصلاحية (`Authority`)، الملكية (`Ownership`)، ومصادر الحقيقة (`Sources of Truth`)؛ للتمييز الدقيق بين الوثائق النشطة والوثائق المكتملة أو التاريخية. |
| **`Documentation Architect / Information Architect`** | الدور المكمّل | تصميم هيكل الأرشيف (`docs/archive/`)، قواعد التصنيف والتسمية، إعادة التموضع، وضمان سلامة الروابط (`Link Integrity`) والفهارس عند النقل. |

> **ضابط حوكمة:** لا يغيّر الوكيل الدور المعتمد ضمنيًا، ولا ينفّذ أي عملية نقل أو تعديل أو حذف أثناء مرحلة `Audit-Only` (القسم 9: *Safety and Change Control*).

---

## 2. البروتوكولات المرجعية المعتمدة من المهارة

تُطبَّق البروتوكولات التالية من [`references/`](../../.agent/skills/documentation-auditor-2.0/references):

1. [`COVERAGE_MATRIX.md`](../../.agent/skills/documentation-auditor-2.0/references/COVERAGE_MATRIX.md) — لضمان حصر وتغطية جميع ملفات `docs/` بنسبة 100% دون استثناء صامت.
2. [`DEPENDENCY_ANALYSIS.md`](../../.agent/skills/documentation-auditor-2.0/references/DEPENDENCY_ANALYSIS.md) — لبناء سجل الروابط الواردة والصادرة وفحص أثر النقل قبل أي تعديل.
3. [`EVIDENCE_CONFIDENCE.md`](../../.agent/skills/documentation-auditor-2.0/references/EVIDENCE_CONFIDENCE.md) و[`RISK_SCORING.md`](../../.agent/skills/documentation-auditor-2.0/references/RISK_SCORING.md) — لتقييم قوة الدليل ومستوى المخاطر لكل توصية أرشفة.
4. [`REPORT_COMPLETENESS_GATE.md`](../../.agent/skills/documentation-auditor-2.0/references/REPORT_COMPLETENESS_GATE.md) — بوابة التحقق من اكتمال تقرير التدقيق قبل رفعه للاعتماد.
5. [`REMEDIATION_VERIFICATION.md`](../../.agent/skills/documentation-auditor-2.0/references/REMEDIATION_VERIFICATION.md) — للتحقق بعد التنفيذ من سلامة الروابط ومطابقة الحالة النهائية للخطة المعتمدة.

---

## 3. التقييم المبدئي للنطاق (82 ملفًا)

| المجموعة | المسار | العدد التقريبي | التصنيف المبدئي |
| --- | --- | --- | --- |
| خطة Stitch المكتملة | [`stitch_ui_integration_impl_plan.md`](../stitch_ui_integration_impl_plan.md) و[`plans/stitch_ui_integration/`](stitch_ui_integration/01-phase-foundation-appshell-routing.md) | 6 ملفات | مرشحة للأرشفة (معتمدة ومغلقة في `2026-12-11`) |
| سجلات ARD السابقة | [`ard/`](../ard/ARD-P1-01.md) (`ARD-P1-*`..`ARD-P5-*`) | 18 ملفًا | مرشحة للأرشفة أو العزل حسب قرار المالك وتوافق `execution_plan_safety` |
| خطة المستودعات وDI | [`plans/repositories_and_di_plan.md`](repositories_and_di_plan.md) | 1 ملف | مرشحة للأرشفة (نُفذت في `commit 37e0f86` بتاريخ `2026-12-14` مع وجود إشارة إليها في الخطة النشطة) |
| خطة التكامل الإنتاجي | [`plans/frontend_production_integration_plan/`](frontend_production_integration_plan/frontend_production_integration_impl_plan.md) | 5 ملفات | **نشطة حاليًا — تُستثنى من الأرشفة** |
| مراجع الخلفية والعقود | [`architecture/`](../architecture/ADR/README.md)، [`contracts/`](../contracts/openapi/v1/errors-contract.md)، [`domain/`](../domain/README.md)، [`operations/`](../operations/configuration-reference.md)، [`ui-requirements/`](../ui-requirements/README.md)، [`docs/README.md`](../README.md) | 39 ملفًا | **مراجع نشطة — تُستثنى من الأرشفة** |
| وثائق UX | [`ux/`](../ux/00-overview.md) | 14 ملفًا | **تحتاج فرزًا دقيقًا** (تمييز المواصفات النشطة عن المخرجات التاريخية مثل `stitch-prompts.md`) |

---

## 4. المراحل التنفيذية

### المرحلة 1: الجرد وبناء مصفوفة التغطية (Inventory & Coverage)
* **الهدف:** حصر كل ملف داخل `docs/` وإدخاله في مصفوفة التغطية بحالة أولية `DISCOVERED`.
* **الأنشطة:**
  1. تعداد جميع الملفات (82 ملفًا + أي ملفات تُضاف لاحقًا) مع تسجيل المسار، الحجم، وتاريخ آخر تعديل.
  2. فحص الملفات غير المنسّقة أو الفارغة أو المكررة تطابقًا حرفيًا (`Exact Duplicates`).
  3. تحديد أي ملفات غير قابلة للقراءة وتسجيلها صراحةً كـ `BLOCKED` / `UNREADABLE` دون استبعادها.
* **المخرج:** جدول جرد مكتمل التغطية (`COVERAGE_MATRIX`).

### المرحلة 2: التدقيق الميداني وتقييم دورة الحياة (Lifecycle & Evidence Audit)
* **الهدف:** قراءة المحتوى الفعلي لكل وثيقة والتحقق من وضعها أمام الكود وسجل Git، لا الاعتماد على اسم الملف فقط.
* **الأنشطة:**
  1. التحقق من حالة الخطط والسجلات مقابل الكود الحالي وتاريخ التعديلات.
  2. تطبيق بنود القسم **3.8 (Archiving and lifecycle)** على كل مرشح للأرشفة:
     * سبب توقف النشاط (مكتمل / مستبدل / تاريخي).
     * القيمة التاريخية أو الإثباتية (لماذا `ARCHIVE TO` وليس `DELETE CANDIDATE`).
     * البديل النشط المعتمد (أو توثيق عدم وجود بديل).
     * وجهة الأرشفة المقترحة.
     * نص إشعار الأرشفة المطلوب.
     * الفهارس والروابط المتأثرة.
  3. إسناد قرار نهائي (`Disposition`) لكل ملف: `KEEP` أو `UPDATE` أو `ARCHIVE TO <path>` أو `MERGE INTO <path>` أو `DELETE CANDIDATE` أو `OWNER DECISION REQUIRED`.
* **المخرج:** سجل تدقيق دورة الحياة مدعومًا بالأدلة ومستويات الثقة (`EVIDENCE_CONFIDENCE`).

### المرحلة 3: تحليل الاعتماديات وتأثير الروابط (Dependency & Impact Analysis)
* **الهدف:** منع كسر أي رابط داخلي أو خارجي أو أتمتة مهارات عند نقل الملفات.
* **الأنشطة:**
  1. فحص الروابط الداخلية بين ملفات `docs/`.
  2. فحص الإشارات الحرفية والمسارية من خارج `docs/`، وبشكل خاص:
     * [`README.md`](../../README.md)
     * [`packages/sales_api/`](../../packages/sales_api/README.md)
     * [`stitch_arabic_enterprise_o2c_system/`](../../stitch_arabic_enterprise_o2c_system/evidence_register_a94635.md)
     * مهارات [`execution_plan_safety`](../../.agent/skills/execution_plan_safety/README.md) التي تشير إلى `docs/ard/ARD-<task-id>.md` و`docs/<plan-type>_impl_plan.md`.
  3. تحديد نقاط التجميع عالية الارتباط (`High Fan-in`) وتوثيق خطة تحديثها.
* **المخرج:** سجل الاعتماديات وخطة معالجة الروابط المتأثرة.

### المرحلة 4: تصميم هيكل الأرشيف وبوابة الاعتماد (Archive Design & Approval Gate)
* **الهدف:** تثبيت البنية المستهدفة للأرشيف والحصول على موافقة المالك قبل أي تعديل.
* **الهيكل المقترح للأرشيف:**
  ```text
  docs/
  ├── archive/
  │   ├── README.md                          # فهرس الأرشيف والبدائل النشطة
  │   ├── 2026-12-stitch-ui-integration/     # خطة Stitch + مراحلها + سجلات ARD الخاصة بها (عند الاعتماد)
  │   ├── 2026-12-repositories-and-di/       # خطة بناء المستودعات وGetIt بعد اكتمالها
  │   └── ux-historical/                     # (اختياري) أي ملفات UX تاريخية تُفرز في المرحلة 2
  ```
* **نموذج إشعار الأرشفة الموحد (يُضاف أعلى كل ملف مؤرشف):**
  ```markdown
  > [!NOTE]
  > **حالة الوثيقة:** مؤرشفة (`Archived`) | **تاريخ الأرشفة:** YYYY-MM-DD
  > **السبب:** <سبب الأرشفة الموثق>
  > **المرجع النشط البديل:** <رابط البديل أو "لا يوجد — سجل تاريخي">
  ```
* **البوابة:** تطبيق [`REPORT_COMPLETENESS_GATE.md`](../../.agent/skills/documentation-auditor-2.0/references/REPORT_COMPLETENESS_GATE.md) ورفع التقرير النهائي للاعتماد. **يتوقف التنفيذ هنا لحين موافقة المالك.**

### المرحلة 5: التنفيذ المتحكم فيه (Controlled Remediation — بعد الاعتماد فقط)
* **الهدف:** تنفيذ النقل والتوثيق بأقل أثر وأعلى موثوقية.
* **الأنشطة:**
  1. إنشاء `docs/archive/` وملف الفهرس `docs/archive/README.md`.
  2. نقل الملفات المعتمدة باستخدام `git mv` للحفاظ على سجل Git التاريخي.
  3. إدراج إشعار الأرشفة في أعلى كل ملف مؤرشف دون تعديل المتن التاريخي.
  4. تحديث الروابط في [`docs/README.md`](../README.md) و[`frontend_production_integration_impl_plan.md`](frontend_production_integration_plan/frontend_production_integration_impl_plan.md) وأي ملفات متأثرة محددة في المرحلة 3.

### المرحلة 6: التحقق بعد التنفيذ وإغلاق المهمة (Post-Remediation Verification)
* **الهدف:** إثبات خلو المستودع من الروابط المكسورة ومطابقة النتيجة للخطة المعتمدة.
* **الأنشطة:**
  1. تطبيق [`REMEDIATION_VERIFICATION.md`](../../.agent/skills/documentation-auditor-2.0/references/REMEDIATION_VERIFICATION.md).
  2. البحث الشامل عن المسارات القديمة للتأكد من عدم وجود مراجع يتيمة أو مكسورة.
  3. التأكد من بقاء المجلدات والخطط النشطة سليمة ومفهرسة.
  4. إصدار ملخص الإغلاق النهائي بما تغيّر وما بقي قرارًا مفتوحًا (إن وجد).

---

## 5. معايير القبول (Acceptance Criteria)

1. تغطية **100%** من ملفات `docs/` في مصفوفة التغطية بحالة نهائية موثقة.
2. بقاء جميع الوثائق النشطة ومراجع الخلفية (`architecture/`, `contracts/`, `domain/`, `operations/`, `ui-requirements/`, `plans/frontend_production_integration_plan/`) في مواقعها دون مساس.
3. نقل كل ملف مؤرشف عبر `git mv` مع وجود إشعار الأرشفة القياسي في أعلاه وفهرسته في `docs/archive/README.md`.
4. **صفر** روابط مكسورة ناتجة عن الأرشفة في `docs/` أو خارجه.
5. مطابقة الحالة النهائية مع القرارات المعتمدة من المالك.

---

## 6. قرارات مطلوبة من المالك قبل بدء التنفيذ

1. **سجلات `docs/ard/`:** هل تُؤرشف ملفات `ARD-P1-*..P5-*` الخاصة بمبادرة `stitch_ui_integration` ضمن `docs/archive/2026-12-stitch-ui-integration/ard/`، أم يُفضَّل إبقاؤها داخل `docs/ard/` (أو `docs/ard/archive/`) لارتباط المجلد بمهارة `execution_plan_safety`؟
2. **ملفات `docs/ux/`:** هل يُستثنى مجلد `docs/ux/` بالكامل من الأرشفة حاليًا، أم يُفرز لأرشفة الملفات ذات الطابع التنفيذي التاريخي فقط (مثل `stitch-prompts.md`) مع إبقاء مواصفات التصميم والواجهات نشطة؟
3. **بدء المرحلة 1–4 (`Audit-Only`):** هل نعتمد البدء فورًا بمرحلة التدقيق والجرد وإصدار مصفوفة القرار النهائية لعرضها عليك قبل أي نقل؟
