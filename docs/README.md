# وثائق واجهة قطاع المبيعات (Sales Frontend Docs)

هذا المجلد يجمع الوثائق اللازمة لتطوير واجهة `sales_sector_frontend`.

## المصدر (Source of Truth)

- العقد والقرارات المعمارية والمعمارية الدومينية **مصدرها الأساسي** هو مستودع الخلفية:
  - `/home/osm/StudioProjects/cashflow_system/sales_backend/docs`
- نُسخت الوثائق أدناه محليًا لتسهيل عمل فريق الواجهة وتتبعها؛ عند وجود تعارض تُعتمد نسخة الباكند ثم تُحدَّث هذه النسخة.

**لقطة النسخ:** من `sales_backend` commit `31e4abd` (2026-12-11).

## ما الذي تم تضمينه

### 1) العقود (Contracts) — ضروري

- [`contracts/openapi/v1/openapi.yaml`](contracts/openapi/v1/openapi.yaml) — عقد REST الفعلي (مصدر لحزمة `packages/sales_api` وسلوك الشاشات).
- [`contracts/openapi/v1/errors-contract.md`](contracts/openapi/v1/errors-contract.md) — بنية الأخطاء/الأكواد/`correlation_id`.

### 2) متطلبات الواجهة (Product/UI Requirements) — ضروري

- [`ui-requirements/`](ui-requirements/README.md) — الحزمة الكاملة (`README` + `01..07`: القدرات، الأدوار، الاحتياجات، IA/الشاشات، العقود، الفجوات/الأولويات، السجلات/القبول).
- ملاحظة: هذا يحل المراجع النسبية من `docs/ux/*` إلى `../ui-requirements/*`.

### 3) معمارية وسياق الدومين — مهم

- [`architecture/SALES_BACKEND_ARCHITECTURE_AND_INTEGRATION_SPEC_V1.md`](architecture/SALES_BACKEND_ARCHITECTURE_AND_INTEGRATION_SPEC_V1.md)
- [`architecture/GLOSSARY_AND_FINANCIAL_INVARIANTS.md`](architecture/GLOSSARY_AND_FINANCIAL_INVARIANTS.md)
- [`architecture/O2C_WORKFLOW_AND_EVENT_CHOREOGRAPHY.md`](architecture/O2C_WORKFLOW_AND_EVENT_CHOREOGRAPHY.md)
- [`architecture/ADR/`](architecture/ADR/README.md) — قرارات معمارية (idempotency/state/credit/exposure).

### 4) التشغيل/التهيئة (الجزء ذي صلة بالواجهة)

- [`operations/configuration-reference.md`](operations/configuration-reference.md) — مرجع التهيئة (استخدمه لاستخراج ما يخص API/auth/CORS/الجلسة).

### 5) وثائق المجال ودورة الحياة (Domain) — مهم لقرارات UI

- [`architecture/O2C_WORKFLOW_AND_EVENT_CHOREOGRAPHY.md`](architecture/O2C_WORKFLOW_AND_EVENT_CHOREOGRAPHY.md) (مرجع دورة O2C المستخدم في المجال)
- [`domain/modules/`](domain/README.md) — دورات حياة/قواعد الوحدات المؤثرة على الواجهة:
  - `04-quotations`, `05-credit`, `06-orders`, `07-fulfillment`, `08-invoicing`, `09-payments`, `10-returns`
  - سياق داعم: `01-customers`, `02-catalog`, `03-pricing`, `11-integration`, `12-sales-reporting`, `13-audit`, `14-security`
- [`domain/MODULAR_MONOLITH_AND_DDD_MODULE_ANALYSIS.md`](domain/MODULAR_MONOLITH_AND_DDD_MODULE_ANALYSIS.md) — خريطة الوحدات.
- [`domain/BR_TRACEABILITY_MATRIX.md`](domain/BR_TRACEABILITY_MATRIX.md) — تتبع قواعد العمل.

### 6) UX (موجود مسبقًا)

- [`ux/`](ux/00-overview.md) — مخطط تجربة المستخدم/الشاشات/التصميم/التحقق.

## قاعدة منع الانحراف (Drift)

- لا تعدّل عقود OpenAPI محليًا إلا كمرآة لنسخة الباكند المعتمدة.
- عند تحديث نسخة الباكند، حدّث الملفات المنسوخة واذكر commit/التاريخ الجديد في هذا الملف.
