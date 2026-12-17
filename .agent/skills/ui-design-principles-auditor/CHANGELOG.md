# سجل التغييرات (`CHANGELOG`) — `ui-design-principles-auditor`

## `[2.9.0]` — `2026-12-17`

### الإصلاحات والتحسينات

- **تصحيح تصنيف النصوص الكبيرة (`is_wcag_large_text`):** فصل وحدة `pt` (`18pt` عادي / `14pt` عريض) عن الوحدات المكافئة لبكسل CSS (`px`, `dp`, `sp` عند `24` عادي / `18.67` عريض) وفق WCAG 2.2 وWCAG2ICT.
- **حساب أسوأ لون في التدرجات ورفض شفافية الخلفية الصلبة:** أخذ عينات استيفاء خطي عبر نقاط التدرج (`_resolve_gradient_worst_color`) بدل الاعتماد الأعمى على `interpolated_worst_color`، ورفض `solid_color` غير المعتم برمز `E_DYNAMIC_BG`.
- **توحيد عقد JSON (`contrast-contract.schema.json`):** دعم `oneOf` بين `RequestEnvelope` و`ContractRecord` والتحقق من `response` عند تمريره.
- **تعميق `validate_report.py`:** رفض تركيبة `High / P2` غير الصالحة، مطابقة `Needs Verification` مع الاكتشافات، التحقق من `الموقع الدقيق`، وإلزام `Comprehensive Audit` بقائمة تغطية `Files Covered / Covered Screens`.
- **توحيد الإصدارات وإضافة توضيح `WCAG2ICT Reflow`:** توحيد جميع الملفات المرجعية عند `2.9.0` وإضافة ملاحظة أقرب عرض ضيق متاح في التطبيقات الأصلية.

## `[2.8.1]` — `2026-12-17`

- توحيد تحليل ألوان 8 خانات بين `#RRGGBBAA` (الويب) و`0xAARRGGBB` (Flutter/Android).
- إضافة التحقق المنطقي لاستجابة التباين (`validate_response_business_rules`) وفحص إصدار `color-contrast-auditor` (`E_VERSION_MISMATCH`).
- فصل الاختبارات إلى `UnitTests` (مستقلة بلا اعتماد خارجي) و`IntegrationTests` و`ReportValidatorE2ETests`.
- إضافة فحوص اتساق دلالي في `validate_report.py` (تفرد `UID`، مطابقة الإحصاءات، ومنع المعرفات الوهمية).

## `[2.8.0]` — `2026-12-17`

- إصلاح دمج الشفافية متعدد الطبقات (`alpha_stack`) بمعادلة Porter-Duff source-over.
- ربط `check_contrast_bridge.py` فعليًا بـ `contrast-contract.schema.json`.
- تصحيح أولوية `UID-003` في النموذج الثالث من `P1` إلى `P2`.

## `[2.7.0]` — `2026-12-17`

- إضافة أوضاع التدقيق (`Quick Audit` / `Comprehensive Audit`)، ودليل التنفيذ العملي، والوحدات الخمس (`audit-modules.md`)، والنماذج المرجعية (`report-examples.md`)، ومدقق التقارير (`validate_report.py`).

## `[2.6.0]` & `[2.2.0]`

- تأسيس البنية المنهجية ذات الطبقات الخمس (`E1`–`E4`)، وإجراءات `RUN-001` التجريبية على `sales_sector_frontend` (`v2.2.0`).
