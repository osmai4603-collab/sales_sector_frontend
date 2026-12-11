# وثائق المجال ودورات الحياة

هذه الوثائق تشرح قواعد المجال وحالات الكيانات وانتقالاتها التي تؤثر في سلوك الشاشات والقيود والرسائل.

## المصدر المرجعي

- المصدر: `sales_backend/docs`، مستودع شقيق لمشروع الواجهة.
- نسخة النسخ: commit `31e4abd` بتاريخ `2026-12-11`.
- نسخة الباكند هي مصدر الحقيقة (SSOT). عند الاختلاف، تُعتمد وثائق الباكند ثم تُحدّث هذه النسخ المحلية.
- متن ملفات `modules/` منسوخ من `sales_backend/docs/analysis/`، مع تعديل الروابط النسبية المحلية فقط لتطابق مواقعها هنا. قد تشير بعض الوثائق إلى ملفات أخرى غير منسوخة؛ راجع المصدر عند الحاجة.

## الملفات

- [دورة Order-to-Cash وتنظيم الأحداث](../architecture/O2C_WORKFLOW_AND_EVENT_CHOREOGRAPHY.md)
- [المصطلحات والثوابت المالية](../architecture/GLOSSARY_AND_FINANCIAL_INVARIANTS.md)
- [مواصفة معمارية الخلفية والتكامل](../architecture/SALES_BACKEND_ARCHITECTURE_AND_INTEGRATION_SPEC_V1.md)
- [01 العملاء](modules/01-customers.md)
- [02 الكتالوج](modules/02-catalog.md)
- [03 التسعير](modules/03-pricing.md)
- [04 عروض الأسعار](modules/04-quotations.md)
- [05 الائتمان](modules/05-credit.md)
- [06 أوامر البيع](modules/06-orders.md)
- [07 التنفيذ والتسليم](modules/07-fulfillment.md)
- [08 الفوترة](modules/08-invoicing.md)
- [09 المدفوعات](modules/09-payments.md)
- [10 المرتجعات](modules/10-returns.md)
- [11 التكامل](modules/11-integration.md)
- [12 تقارير المبيعات](modules/12-sales-reporting.md)
- [13 التدقيق](modules/13-audit.md)
- [14 الأمن](modules/14-security.md)
- [مصفوفة تتبع قواعد العمل](BR_TRACEABILITY_MATRIX.md)
- [تحليل الوحدات والاعتماديات](MODULAR_MONOLITH_AND_DDD_MODULE_ANALYSIS.md)
