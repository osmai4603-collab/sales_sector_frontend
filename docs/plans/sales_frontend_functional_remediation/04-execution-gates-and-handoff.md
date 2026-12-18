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

## 7) سجل baseline لـ P0-02 وبوابتا أول مهمة

**وقت الالتقاط:** 2026-12-18. **النطاق:** فحص قبلي فقط؛ لم تُعدّل ملفات كود.

| البند | الأمر/الدليل | النتيجة |
| --- | --- | --- |
| حالة المستودع | `git status --short --branch` | `## main...origin/main`؛ لا تغييرات مرحّلة/غير مرحّلة ظاهرة. |
| فروق/ملفات جديدة | `git diff --quiet`; `git diff --cached --quiet`; `git ls-files --others --exclude-standard` | لا فروق ولا ملفات غير متعقبة؛ رموز الخروج صفر. |
| HEAD والفرع | `git branch --show-current`; `git rev-parse HEAD` | `main`; `5fa62be0de12e830845ffb64b07e26b739c31917`. |
| Flutter/Dart | `flutter --version`; `dart --version` | Flutter `3.44.6` stable؛ Dart `3.12.2` على `linux_x64`. |
| تحليل قبلي | `flutter analyze` | نجح؛ `No issues found!`؛ انتهى خلال 13.5 ثانية. |
| الاختبارات | `flutter test` | `NOT_RUN`: لم يتغير كود في P0 ولم يُحدد اختبار مستهدف لمهمة P1 بعد؛ لا تُنسب نتيجة نجاح للاختبارات. |

**بوابات أول مهمة تنفيذية (P1-01):**

| Gate | الحالة | الدليل/القيد |
| --- | --- | --- |
| G0 Context | مكتمل | تمت مراجعة نطاق P1-01 واعتمادياته ومعايير not-found؛ لا تغيير عقد API. |
| G1 Repository | مكتمل baseline | الحالة والفرع وHEAD والأدوات ونتيجة `flutter analyze` أعلاه؛ يعاد فحص Git مباشرة قبل بدء P1. |
| G2 Ownership | مكتمل | P1-01 يملك شاشات/اختبارات deliveries فقط؛ GitHub Copilot هو المالك الوحيد لـ `app_router.dart`، و`app_routes.dart` خارج نطاق P1-01. يعاد الفحص إذا تغير المنفذ. |
| G3 Risk | NOT_RUN | يُستكمل قبل أي تعديل P1؛ الخطر الأساسي تسليم على أمر خاطئ. |
| G4 Change | NOT_RUN | لا تغيير كود بدأ. |
| G5 Verification | NOT_RUN | لا اختبار تغيرات؛ baseline analyze فقط. |
| G6 Independent Review | NOT_RUN | مطلوب بعد تنفيذ P1-01. |
| G7 Integration | NOT_RUN | يتطلب بيئة API/بيانات اختبار عند تنفيذ المهمة. |
| G8 Handoff | NOT_RUN | يستكمل عند تسليم P1-01. |

**حد التوقف:** إذا اختلف `git status` عن baseline أو ظهرت تغييرات متداخلة في ملفات deliveries/router، تحفظ كما هي ويوقف العمل على الملفات المتأثرة حتى يتضح المالك. لا يجيز baseline بدء P1 قبل اعتماد المرحلة رسميًا.

## 8) سجل تنفيذ P1 والتسليم

**وقت التحقق:** 2026-12-18T04:40:29+03:00. **حالة P0:** معتمدة وفق سجل الخطة. **حالة P1:** معتمدة للتنفيذ فقط بطلب المستخدم بتاريخ 2026-12-18 04:40:29+03:00؛ G7 ما زالت BLOCKED، والمرحلة غير معتمدة للإطلاق.

### ترتيب التنفيذ والملكية

- **بالتوازي بعد اعتماد P0:** `P1-01` (delivery screen/tests)، `P1-02` (invoicing screen/tests + مقطع invoices فقط في `app_router.dart`)، `P1-03` (payment UI/tests). ملكيات منفصلة؛ لا يحرر أي منفذ ملفات غير مهمته، ومالك واحد فقط لـ `app_router.dart`.
- **بالتتابع:** بدأ `P1-04` بعد تسليم `P1-03` لأنه يحرر نطاق payments نفسه.
- تعديلات المستخدم السابقة في ملفات الخطة محفوظة؛ أضيفت سجلات الاعتماد والتسليم دون استبدال التغييرات الموجودة.

### نتيجة البوابات

| المهمة | G0 | G1 | G2 | G3 | G4 | G5 | G6 | G7 | G8 | الدليل/القيد |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `P1-01` | PASS | PASS | PASS | PASS | PASS | PASS | PASS | BLOCKED | PASS | اختبار order_id المجهول/المتعارض؛ مراجعة مستقلة؛ smoke test حي غير متاح |
| `P1-02` | PASS | PASS | PASS | PASS | PASS | PASS | PASS | BLOCKED | PASS | 10 اختبارات فوترة؛ ربط controller في المسار الافتراضي؛ API حي غير متاح |
| `P1-03` | PASS | PASS | PASS | PASS | PASS | PASS | PASS | BLOCKED | PASS | UUID وcurrency واختبارات الدفع/المقدمة/الاسترداد؛ finding missing-controller عولج |
| `P1-04` | PASS | PASS | PASS | PASS | PASS | PASS | PASS | BLOCKED | PASS | UUID حسب OpenAPI، حد الرصيد، منع التكرار، فشل API؛ مراجعة مستقلة بلا findings |

### أدلة التحقق والقيود

- VS Code Test Runner: **23 passed, 0 failed** للملفات المستهدفة في P1:
  - `test/ui/screens/deliveries/delivery_recording_screen_test.dart`
  - `test/invoicing_screen_test.dart`
  - `test/screens/payments_screen_test.dart`
- VS Code Problems: لا أخطاء تشخيصية في ملفات Dart المستهدفة بعد الإصلاح.
- `git diff --check`: ناجح.
- أوامر CLI `flutter test` و`flutter analyze`: **NOT_RUN** لعدم توفر `flutter`/`dart` في PATH؛ جرى التحقق من الاختبارات عبر VS Code Test Runner بدلًا منها.
- لا تتوفر بيئة API/بيانات حية في هذه الجلسة؛ لم يُنفذ تحقق تكاملي حي للتسليم/الفواتير/المدفوعات/التخصيص.
- مراجعتان مستقلتان: مراجعة `P1-01..P1-03` (أُصلح finding لمسار controller غير المتاح الذي كان قد يعرض نجاحًا محليًا)، ومراجعة `P1-04` (لا توجد findings جوهرية).

### سجلات Handoff

- `p1-01-handoff.yaml`
- `p1-02-handoff.yaml`
- `p1-03-handoff.yaml`
- `p1-04-handoff.yaml`

**قرار المرحلة:** اعتماد تنفيذ P1 استثنائيًا بناءً على اختيار المستخدم؛ لا يُسجل ذلك كاعتماد إطلاق. تبقى G7 والتحقق من API المنشور حاجزًا إلزاميًا قبل الإطلاق، خاصةً أن عقد OpenAPI لا يثبت وحده سلوك الخادم الفعلي أو إعدادات العملة/حالة الفاتورة.

## 9) سجل تنفيذ P2 والتوازي

**التاريخ:** 2026-12-18. **الأساس:** P1 معتمدة للتنفيذ فقط؛ لا يُعد هذا السجل اعتمادًا للإطلاق.

### خطة التوازي المنفذة

| الموجة | المهام المتزامنة | حواجز الملكية/الاعتماد |
| --- | --- | --- |
| 1 | `P2-01` مع `P2-03` في مسار واحد يملكه محرر router؛ بالتوازي مع `P2-02` و`P2-05` | جُمعت `P2-01/P2-03` لأنهما تتقاطعان على `app_router.dart`/`app_routes.dart`. لم يعمل وكيلان على الملف نفسه. |
| 2 | `P2-04` بعد اكتمال `P2-02`، وبالتوازي مع بقايا مسار router فقط على ملفات payments منفصلة | احترمت اعتماد `P2-04` على `P2-02` في الخطة الرئيسية؛ تغييرات router مرّت عبر مالك واحد. |

### بوابات ونتائج التنفيذ

| Gate | الحالة | الدليل/القيد |
| --- | --- | --- |
| G0 Context | PASS | مراجعة P1 المعتمدة، DR-001/002/005، وحدود P2 قبل التنفيذ. |
| G1 Repository | PASS | الفرع `main` والـworktree نظيف قبل التنفيذ؛ لا تغييرات مستخدم سابقة. |
| G2 Ownership | PASS | ثبتت ملكية router لمحرر واحد؛ فصل returns/quotations/payments/deliveries/customer files؛ لا تعارضات بعد الدمج. |
| G3 Risk | PASS WITH LIMITS | لم يتغير OpenAPI؛ اكتُشفت حقول ناقصة (delivery date، reject reason، invoice open balance) وسُجلت كقيود صريحة. |
| G4 Change | PASS | التغييرات بقيت ضمن P2؛ توسعة P2-04 موثقة في CHG-005/006 وباختيار المستخدم. |
| G5 Verification | PASS | 54 اختبارًا مركّزًا ناجحًا عبر VS Code Test Runner؛ Problems و`git diff --check` بلا أخطاء. |
| G6 Independent Review | PENDING | مراجعة مستقلة لتغييرات P2 جارية؛ لا يُغلق قبل معالجة findings أو توثيقها. |
| G7 Integration | BLOCKED | لا توجد بيئة API/بيانات حية للتحقق من reject، invoice balance، أو تاريخ التسليم. |
| G8 Handoff | PENDING | يُغلق بعد اكتمال G6 وتثبيت النتائج والقيود في سجل الخطة. |

### حدود العقد المعتمدة

- `GET /deliveries` و`Delivery` لا يقدمان تاريخ تسليم؛ تعرض الشاشة `—` دون اختلاق قيمة.
- `POST /returns/{id}/reject` لا يقبل request body؛ لا يُرسل سبب رفض غير موثق.
- `Invoice` لا يتضمن `open_balance`، و`POST /payments/{id}/allocate` يعالج فاتورة واحدة؛ المستخدم اعتمد تحقق الرصيد المفتوح من الخادم، مع طلبات متسلسلة idempotent عند تعدد الفواتير وإظهار الفشل الجزئي.
- لا يُجرى أي تحقق حي أو تعديل عقد API ضمن P2 الحالي.
