# 04 — بوابات التنفيذ وعقد التسليم

## 1) استخدام مهارة execution-safety

قبل أي مهمة تنفيذية (P1+): طبّق `.agent/skills/execution_plan_safety/execution-safety/SKILL.md` وسجّل البوابات أدناه. لا تنتقل من التخطيط إلى تعديل الكود بدون G0-G3 على الأقل.

### قالب سجل G0-G8 (انسخه لكل مهمة)

| Gate | الحالة | وقت الفحص | المنفذ | الأمر/الإجراء | رمز الخروج | مرجع الدليل | القيود/الخطوة التالية |
| --- | --- | --- | --- | --- | --- | --- | --- |
| G0 Context | NOT_RUN | — | — | — | — | — | — |
| G1 Repository | NOT_RUN | — | — | — | — | — | — |
| G2 Ownership | NOT_RUN | — | — | — | — | — | — |
| G3 Risk | NOT_RUN | — | — | — | — | — | — |
| G4 Change | NOT_RUN | — | — | — | — | — | — |
| G5 Verification | NOT_RUN | — | — | — | — | — | — |
| G6 Independent Review | NOT_RUN | — | — | — | — | — | — |
| G7 Integration | NOT_RUN | — | — | — | — | — | — |
| G8 Handoff | NOT_RUN | — | — | — | — | — | — |

## 2) فحوصات إلزامية حسب نوع المهمة

### لكل مهام الكود (P1-P3)

- `git status --short --branch` قبل وبعد.
- حصر diff على نطاق المهمة فقط.
- توثيق أي تعديلات مستخدم موجودة مسبقًا وعدم لمسها.
- عدم تشغيل أوامر إتلافية (reset/checkout --) على ملفات غير مملوكة.

### تحقق أوامر (عند توفر الأدوات)

- `flutter analyze` (أو `dart analyze`) على الحزمة/المشروع.
- اختبارات مستهدفة: `flutter test <path>` للودجت/الوحدة المتأثرة.
- إن تعذر التشغيل: `NOT_RUN` + سبب + أثر + منع الإغلاق النهائي.

### تحقق تكاملي حي (قبل اعتماد P3)

مسارات حرجة 최소:
1. Delivery: فتح `/deliveries/new?order_id=<unknown>` => لا تسجيل على أمر بديل.
2. Delivery: تسجيل تسليم لأمر مؤكد موجود => يظهر في قائمة/تفاصيل التسليمات.
3. Invoicing: إنشاء مسودة/اعتماد/إصدار note عبر API فعلي (لا local-only).
4. Payments: تسجيل دفعة/مقدمة بعميل UUID حقيقي.
5. Payments: تخصيص دفعة على فاتورة مفتوحة متوافقة العملة/الرصيد.
6. Returns: رفض مرتجع مؤهل => حالة Rejected نهائية.
7. Navigation: من العميل إلى order/quotation مع السياق؛ من order deep link غير موجود => not-found آمن.

## 3) عقد التسليم (Handoff Contract) لكل مهمة

استخدم قالب `.agent/skills/execution_plan_safety/templates/handoff-contract.yaml` وأكمل الحقول. الحد الأدنى المطلوب:

- `schema_version`: "1.0"
- `task_id`, `phase_id`
- `scope.included/excluded`
- `changed_files[]` مع سبب
- `preserved_preexisting_changes[]`
- `gate_results[]` (G0-G8)
- `risk` + `parallelism`
- `evidence[]` لكل معيار قبول
- `tests[]` (أو NOT_RUN معلل)
- `independent_review` (مطلوب للمهام الحرجة مالية/صلاحيات)
- `integration`
- `blockers/known_risks/next_step/commit`

## 4) مصفوفة تحقق القبول (مختصرة)

| المهمة | تحقق آلي | تحقق يدوي/تكاملي | دليل مطلوب |
| --- | --- | --- | --- |
| P1-01 | widget/unit للتسليم unknown order | deep link بorder_id خاطئ | سجل اختبار + لقطة/فيديو قصير |
| P1-02 | widget/controller test للمسار الافتراضي | إنشاء/اعتماد/credit-debit note ضد API | trace طلبات/نتائج + ARD |
| P1-03 | test أن payload يحمل customer UUID | تسجيل دفعة/مقدمة من UI | request payload evidence |
| P1-04 | unit validation tests | محاولة تخصيص فوق الرصيد/عملة خاطئة | نتيجة UI + API error |
| P2-01 | route/widget tests | فتح قائمة/تفاصيل تسليم | screenshots |
| P2-02 | widget test لحالة Rejected | رفض مرتجع حي | حالة نهائية + audit trail إن توفر |
| P2-03 | route guard tests | مستخدم create-only يصل وينشئ | evidence صلاحيات |
| P2-04 | widget tests للتخصيص | تخصيص متعدد/حدود رصيد | قبل/بعد balances |
| P2-05 | widget test لغياب أزرار غير معتمدة | مراجعة UI quotations | screenshot |
| P3-01 | tests filters/pagination | التنقل عبر صفحات/No Results | screenshots |
| P3-02 | navigation tests | customer->order/quote context | screenshots |
| P3-03 | docs diff review | N/A | diff + checklist |
| P3-04 | كل ما سبق | smoke test شامل | تقرير اعتماد |

## 5) معيار "منفذة" (DoD)

لا تُغلق المهمة كـ `منفذة` إلا إذا:
1. كل معايير القبول لها دليل فعلي.
2. G4/G5 مكتملان (أو موثقان بموافقة استثناء واضحة حيث يسمح).
3. المراجعة المستقلة مكتملة للمهام الحرجة (P1-01..P1-04, P2-02, P2-04, P2-05) أو موثق سبب عدم توفرها مع مخاطرة.
4. لا يوجد تغيير خارج النطاق بدون سجل CHG.
5. تم تحديث الخطة الرئيسية (الحالة/ARD/آخر تحديث).

## 6) مخاطر تنفيذية يجب مراقبتها

- تضارب ملفات مشتركة (`app_router.dart`, `app_routes.dart`).
- انحراف عن العقد بسبب اختلاف backend المنشور عن OpenAPI المرفق.
- إغلاق مهام بدون اختبار Flutter بسبب غياب الأدوات (يجب عدم الادعاء).
- إصلاح UI دون إزالة المسارات المحلية الصامتة.
- تغيير صلاحيات يوسع الوصول أكثر من اللازم.
