# UI Requirements Pack — `sales_backend` (Order-to-Cash)

## 0. Document Control

| Field | Value |
| --- | --- |
| Project | `sales_backend` — Order-to-Cash Modular Monolith |
| Scope | كامل المشروع ([`cmd/api`](../../cmd/api), [`cmd/worker`](../../cmd/worker), [`cmd/admin`](../../cmd/admin), [`internal/modules`](../../internal/modules), [`internal/transport/httpapi`](../../internal/transport/httpapi), [`migrations`](../../migrations), [`docs/openapi/v1`](../openapi/v1)) |
| Source revision/environment | Git commit `31e4abd` (لقطة Backend المعتمدة، وضع القراءة فقط) |
| Version/date | `1.0.0` — `2026-12-11` |
| Baseline pack | None (أول حزمة متطلبات UI للمستودع) |
| Target source revision | `31e4abd` |
| Canonical location | [docs/ui-requirements](.) |
| Reviewers/approvals | معتمد لـ P1-01 بتاريخ `2026-12-17`؛ باقي المراجعات المعمارية والإنتاجية وفق بوابات الخطة |
| Analysis mode | Read-only default (فحص الكود، العقود، الهجرات، والاختبارات بدون تعديل Backend أو الاتصال ببيئة إنتاجية) |
| Prepared by | Backend-to-UI Requirements Analyst |
| Sources examined | [`README.md`](../../README.md), [`go.mod`](../../go.mod), [`configs/config.go`](../../configs/config.go), [`cmd`](../../cmd), [`internal/transport/httpapi`](../../internal/transport/httpapi), [`internal/platform/server/server.go`](../../internal/platform/server/server.go), [`internal/modules`](../../internal/modules), [`migrations`](../../migrations), [`docs/openapi/v1/openapi.yaml`](../openapi/v1/openapi.yaml), [`docs/openapi/v1/errors-contract.md`](../openapi/v1/errors-contract.md), [`docs/reports/PHASE6_RELEASE_READINESS.md`](../reports/PHASE6_RELEASE_READINESS.md) |
| Analysis coverage | Complete for stated HTTP/module discovery scope; runtime execution/DB sandbox tests not executed in this read-only session |
| Exclusions | لم يتم فحص واجهة Frontend حالية (لا توجد واجهة Frontend في المستودع)؛ لم يتم تشغيل بيئة Docker/PostgreSQL Sandbox |
| Release baseline | Provisional / Unapproved (لا يوجد إقرار منتج أو خارطة إطلاق معتمدة بعد) |
| Review status | Approved for P1-01 contract-baseline alignment |

### هيكل حزمة المتطلبات (Pack Navigation)

1. [README.md](README.md) — التحكم بالوثيقة والملخص التنفيذي.
2. [01-discovery-and-capabilities.md](01-discovery-and-capabilities.md) — خريطة قدرات Backend، مصفوفة تغطية الاكتشاف (`COV`)، وفهرس العمليات (`OPR`).
3. [02-domain-and-actors.md](02-domain-and-actors.md) — مفاهيم الأعمال (`DOM`)، دورة الحياة والانتقالات (`STA`)، والأدوار والصلاحيات (`ACT`).
4. [03-needs-and-workflows.md](03-needs-and-workflows.md) — سجل احتياجات المستخدمين والتحقق (`NEED`, `VAL`) ومسارات العمل (`WF`).
5. [04-ia-and-screens.md](04-ia-and-screens.md) — معمارية المعلومات (IA)، فهرس الشاشات (`SCR`)، ومواصفات الشاشات والتفاعلات.
6. [05-contracts-and-boundaries.md](05-contracts-and-boundaries.md) — فهرس عقود Backend وجاهزيتها (`CTR`)، قاموس الحقول (`FLD`)، حدود التكامل (`BND`)، وحالات الواجهة والأخطاء (`ERR`).
7. [06-nfr-priorities-and-gaps.md](06-nfr-priorities-and-gaps.md) — المتطلبات المشتركة وغير الوظيفية (`XCON`, `NFR`)، الفجوات والمخاطر والقرارات (`GAP`, `DEC`)، والأولويات وتخطيط الإصدارات (`PRI`, `REL`).
8. [07-registers-and-validation.md](07-registers-and-validation.md) — السجلات المركزية الموحدة (`Master ID Index`, `UIR`, `EVD`, `AC`)، التتبع ثنائي الاتجاه، بوابات الجودة، وتقرير المدقق (`Validator Report`).

---

## 1.1 مطابقة OpenAPI و`SalesClient`

| وحدة OpenAPI | مسارات `GET` في العقد المعتمد | واجهة `SalesClient` المطابقة | النتيجة |
| --- | --- | --- | --- |
| Customers | `/api/v1/customers`, `/api/v1/customers/{id}` | `CustomersApi.list`, `CustomersApi.get` | متطابق |
| Catalog | `/api/v1/uoms`, `/api/v1/products`, `/api/v1/products/{id}` | `CatalogApi.listUoms`, `CatalogApi.listProducts`, `CatalogApi.getProduct` | متطابق |
| Quotations | `/api/v1/quotations`, `/api/v1/quotations/{id}` | `QuotationsApi.list`, `QuotationsApi.get` | متطابق |
| Orders | `/api/v1/orders`, `/api/v1/orders/{id}` | `OrdersApi.list`, `OrdersApi.get` | متطابق |
| Fulfillment | `/api/v1/deliveries`, `/api/v1/deliveries/{id}` | `FulfillmentApi.list`, `FulfillmentApi.get` | متطابق |
| Invoicing | `/api/v1/invoices`, `/api/v1/invoices/{id}` | `InvoicingApi.list`, `InvoicingApi.get` | متطابق |
| Payments | `/api/v1/payments`, `/api/v1/payments/{id}` | `PaymentsApi.list`, `PaymentsApi.get` | متطابق |
| Returns | `/api/v1/returns`, `/api/v1/returns/{id}` | `ReturnsApi.list`, `ReturnsApi.get` | متطابق |
| Reports | `/api/v1/reports/sales-summary`, `/api/v1/reports/fulfillment-backlog`, `/api/v1/reports/commercial-aging` | `ReportsApi.salesSummary`, `ReportsApi.fulfillmentBacklog`, `ReportsApi.commercialAging` | متطابق مع تعارضات معاملات موثقة أدناه |
| Observability | `/healthz`, `/readyz`, `/metrics` | `ObservabilityApi.health`, `ObservabilityApi.readiness`, `ObservabilityApi.metrics` | متطابق |

الفروقات المسجلة: `GET /api/v1/products` بلا ترقيم في OpenAPI و`GAP-003` تبقى فعالة؛ OpenAPI لا يوثق معاملات تقرير في المسارات بينما `SalesClient` يرسلها، وهي تحتاج استقرار العقد قبل الاعتماد عليها. لا توجد مسارات `GET` متوفرة في OpenAPI دون واجهة مقابلة في `SalesClient`.

## 1. الملخص التنفيذي (Executive Summary)

- **الغرض التجاري (Business purpose):** تمكين فرق المبيعات والمالية والمستودعات والتدقيق من إدارة دورة `Order-to-Cash` (العملاء، الكتالوج، التسعير، عروض الأسعار، أوامر البيع والاعتماد الائتماني/الخصومات، التسليم، الفوترة وإشعارات الخصم/الائتمان، التحصيل والاسترداد، المرتجعات، والتقارير التشغيلية) فوق خدمة `sales_backend`.
- **النطاق والحدود:** يشمل التحليل كامل وحدات `sales_backend` الـ 14 وواجهات HTTP المكشوفة في `internal/transport/httpapi/routes.go` وعمليات الخلفية في `cmd/worker` و`cmd/admin`. لا توجد واجهة مستخدم حالية (Frontend) في المستودع (`CUI` = Not applicable).
- **المستخدمون المستهدفون (`ACT-001`..`ACT-007`):**
  - **مثبت في الكود وRBAC:** `Sales Representative`، `Sales Manager`، `Sales Accountant`، `Cashier`، `Sales Auditor`، `Integration Operator`، `System Administrator`.
  - **غير مؤكد (Unvalidated):** تفاصيل احتياجات المستخدمين الفعلية، رحلات العمل المعتمدة من أصحاب الأعمال، وأهداف الأداء/الإتاحة/التوطين.
- **حالة التحقق من مسارات العمل:** جميع مسارات العمل (`WF-001`..`WF-009`) مصنفة **Unvalidated** من جهة أصحاب المصلحة لأن المستودع لا يحتوي على أبحاث مستخدمين أو قرارات منتج معتمدة، رغم أن السلوك الخلفي مثبت بالكود (`Verified`).
- **ما يمكن بناؤه الآن (Buildable now — Ready):**
  - استعراض الكتالوج القابل للبيع (`GET /api/v1/products`, `GET /api/v1/products/{id}`).
  - عرض ملف عميل معروف المعرّف (`GET /api/v1/customers/{id}`).
  - قوائم العملاء والأوامر والتسليمات والفواتير والمدفوعات والمرتجعات وعروض الأسعار وتفاصيلها وفق مسارات `openapi.yaml`.
  - جلب وحدات القياس عبر `GET /api/v1/uoms`.
  - حاسبة التسعير الفورية (`POST /api/v1/pricing/quotes`).
  - التقارير التشغيلية الثلاثة (`GET /api/v1/reports/sales-summary`, `GET /api/v1/reports/fulfillment-backlog`, `GET /api/v1/reports/commercial-aging`).
- **المشروط (Conditional):**
  - إنشاء العملاء وتغيير حالتهم (`POST /api/v1/customers`, `PATCH /api/v1/customers/{id}/status`)، إنشاء المنتجات (`POST /api/v1/products`)، إنشاء وتأكيد عروض الأسعار (`POST /api/v1/quotations`, `POST /api/v1/quotations/{id}/confirm`)، إنشاء/تأكيد/اعتماد/إلغاء الأوامر، التسليم، الفوترة وإشعارات الخصم/الائتمان، المدفوعات والاسترداد، والمرتجعات — **جميعها مشروطة أو محظورة جزئياً** بسبب:
    1. فروق أداء أو ترقيم متبقية مثل عدم ترقيم `GET /api/v1/products` (`GAP-003`).
    2. تناقض `Idempotency-Key` و`X-Tenant-ID`/`X-Company-ID` بين `openapi.yaml` والتنفيذ الفعلي (`GAP-005`, `GAP-006`).
    3. تضارب حالة HTTP عند إنشاء أمر يتطلب اعتماداً (`201` في الكود مقابل `202` في `openapi.yaml`, `GAP-007`).
    4. تضارب صلاحية رفض المرتجع (`sales.modify` في `routes.go` مقابل `sales.approve` في `openapi.yaml`, `GAP-008`).
    5. حقول JSON غير متسقة (PascalCase مقابل snake_case) ومعاملات ميتة في `POST /api/v1/payments/{id}/allocate` (`GAP-009`, `GAP-010`).
- **المحظور (Blocked):**
  - شاشات إدارة الائتمان، تدقيق السجلات (`audit.read`)، إدارة المستخدمين والأدوار (`system.admin`)، وإعادة تشغيل DLQ/Reconciliation عبر الواجهة (`integration.retry`, `integration.reconcile`) لعدم وجود HTTP endpoints لها (`GAP-011`..`GAP-013`).
  - إرسال/إلغاء/تحويل عروض الأسعار (`Quotation.Send/Cancel/Convert`) لعدم وجود مسارات HTTP لها (`GAP-014`).
- **الجاهزية الكلية (Overall readiness):** **Ready with conditions** على لقطة `31e4abd`. أُغلقت `GAP-001` و`GAP-002` من منظور العقد؛ لا يزال باقي الفجوات الفعلية المسجلة قابلاً للتتبع في الجدول أدناه.
