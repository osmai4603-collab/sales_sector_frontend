# 01 — نتيجة التحقق من تقرير التدقيق

## منهجية التحقق

- نوع التحقق: **ساكن (Static review)** على الكود والوثائق داخل المستودع.
- تاريخ التحقق: 2026-12-18.
- لم يتم تشغيل التطبيق أو اختبارات Flutter/Dart لأن `flutter` و`dart` غير متوفرين في البيئة الحالية.
- لم يتم تنفيذ تكامل حي ضد API منشور؛ تم التحقق فقط من العقود المرفقة بالكود (`docs/contracts/openapi/v1/openapi.yaml`) ومن استدعاءات الواجهة.

## النتيجة الإجمالية

**الحكم: التقرير صحيح جوهريًا.** معظم الادعاءات مثبتة مباشرة من الكود. توجد نقاط قليلة تحتاج صياغة أدق (خصوصًا التمييز بين "العقد موثق" و"الخادم المنشور يعمل به"، وبين "وجود API client" و"الوظيفة معتمدة في UX/OpenAPI")، وهذا ما أشار إليه التقرير نفسه.

## مصفوفة التحقق

| ID | ادعاء التقرير | النتيجة | الدليل | أثر |
| --- | --- | --- | --- | --- |
| FA-01 | شاشة التسليم تختار أول أمر عند عدم العثور على `order_id` ثم تسجل عليه | مثبت | `lib/ui/screens/deliveries/delivery_recording_screen.dart`: عند `initialOrderId` يتم البحث، وعند عدم العثور يستخدم `state.items.first` كبديل؛ ثم الإرسال يستخدم `order.id`. | حرج: تسليم قد يُسجل على أمر خاطئ. |
| FA-02 | دورة الفوترة لا تنفذ على الخادم في المسار الافتراضي | مثبت | `lib/ui/routes/app_router.dart` يبني `InvoicingScreen` بدون `invoicingController`. `lib/ui/screens/invoicing/invoicing_screen.dart` يحمل القائمة عبر controller داخلي، لكن create/approve-post/issue note مشروطة بـ `widget.invoicingController != null` وإلا تغييرات محلية. المسودة المحلية تستخدم `customerId: ''` وسطورو فارغة. | حرج: عمليات مالية تبدو ناجحة محليًا دون أثر API. |
| FA-03 | المدفوعات تستخدم عملاء ثابتين وتمرر الاسم كمعرف | مثبت | `lib/ui/screens/payments/payment_form_card.dart` يحتوي عميلين ثابتين. `lib/ui/screens/payments/payments_screen.dart` يمرر `customerName` كـ `customerId` في record/refund. العملة ثابتة `YER`. | عالٍ: ربط خاطئ لهوية العميل. |
| FA-04 | تخصيص الدفعات لا يطابق UX الجديد | مثبت | `payments_screen.dart` allocation tab يطلب Invoice ID يدويًا، يتحقق فقط من >0 و<= رصيد الدفع. لا يوجد اختيار فواتير عميل مفتوحة، لا تحقق رصيد فاتورة، لا تحقق عملة، لا تحقق حالة COMMERCIAL_POSTED، لا توزيع متعدد. | عالٍ: UX غير مكتمل وخطر إدخال خاطئ. |
| FA-05 | رفض المرتجع معطل + فجوة GAP-008 مغلقة في docs + فقدان حالة Rejected | مثبت | `sales_returns_screen.dart` يعرض GAP-008 blocker ولا يملك زر/إجراء رفض. `_fromViewModel` لا يعالج `rejected` فيتحول إلى `Requested`. في نفس الوقت OpenAPI يوثق `POST /returns/{id}/reject` مع `x-rbac: sales.approve` وdocs تقول GAP-008 Closed. | عالٍ: وظيفة موثقة غير منفذة + عرض حالة خاطئ. |
| FA-06 | لا توجد قائمة/تفاصيل تسليمات | مثبت | `lib/ui/routes/app_routes.dart` فيه `deliveriesNew` فقط. لا routes للتفاصيل/القائمة. الشاشة الحالية تسجيل فقط. | عالٍ: لا يمكن الاستعراض/التحقق. |
| FA-07 | صلاحية إنشاء/وصول العملاء غير متوافقة | مثبت | `app_router.dart` يسمح لمسار customers بـ `sales.read` أو `sales.modify` ويحسب `canCreate` على `sales.modify` فقط. UX spec يذكر `ACT-001 (sales.read/create), ACT-002 (sales.modify)`. | عالٍ: مستخدم مخول create قد لا يرى/يصل حسب المسار الحالي. |
| FA-08 | عروض الأسعار تعرض عمليات خارج النطاق/العقد | مثبت (مع nuance) | `quotations_screen.dart` يعرض Edit/Send/Reject/Cancel/Convert. `docs/ui-requirements/04-ia-and-screens.md` يحدد عدم عرض Send/Cancel/Convert. OpenAPI المرفق لعروض الأسعار يوثق create/list/get/confirm فقط. يوجد client methods إضافية لكنها لا تعادل اعتماد UX/contract نهائي. | عالٍ: عمليات معروضة بلا عقد/نطاق معتمد. |
| FA-09 | القوائم لا تطبق عقد search/filter/pagination الجديد | مثبت جزئيًا | Customers فيه بحث وصفحة لكن حجم 100 وليس عقد UX الموحد؛ products لا يطبق pagination (لكن docs تعتبر استثناء/شرط معروف)؛ quotations/orders/invoices/payments/returns لا توفر q/status/page_size/empty-no-results حسب spec. | متوسط-عالٍ: قابلية استخدام وتوافق spec. |
| FA-10 | أوامر البيع fallback لأمر مختلف + قيم ثابتة | مثبت | `sales_orders_screen.dart` يختار أول أمر عند عدم العثور على `initialOrderId`. نموذج الإنشاء يبدأ بـ `customer-001`, `SKU-1042`. | متوسط-عالٍ: سياق خاطئ وبيانات غير تشغيلية. |
| FA-11 | انتقالات تفقد السياق | مثبت | `customer_profile_card.dart` يذهب إلى `/quotations` و`/orders` بدون customerId. `pricing_simulator_screen.dart` أزرار الانتقال تذهب لمسارات عامة دون نتيجة التسعير. | متوسط: فقدان سياق العمل. |
| FA-12 | التقارير لا تعرض وقت آخر جلب ناجح | مثبت | `reports_screen.dart` يعرض banner "غير متزامنة" وRefresh لكن لا يوجد timestamp آخر fetch ناجح. | منخفض-متوسط. |
| DOC-A | تعارض أقسام قديمة/جديدة في UX spec | مثبت | قسم قديم يذكر GAP-008/009 blockers، وقسم 6 يذكر Ready/Closed لنفس العناصر. | يسبب قرارات تنفيذ متضاربة. |
| DOC-B | تعارض صلاحية الدفع/التخصيص | مثبت | `decision-log.md` وOpenAPI يذكران `sales.payment.record` للدفع/advance/allocate؛ `app_router.dart` و`payments_screen.dart` يفحصان `sales.modify`؛ OpenAPI يجعل refund `sales.modify`. | حرج تشغيليًا للصلاحيات. |

## ما لم يثبته هذا التحقق

- أن الخادم المنشور يطابق OpenAPI المرفق فعليًا.
- أن التدفقات تنجح end-to-end مع بيانات حقيقية.
- أن الاختبارات الحالية تمر (Flutter/Dart غير متوفرين).
- أداء/أمن/بنية الكود (خارج نطاق التدقيق المطلوب).

## توصية تنفيذية

البدء فورًا بـ P0 (حسم القرارات) ثم P1 (سلامة العمليات والربط الحقيقي) قبل أي تحسين UI تجميلي. لا تعتبر أي إصلاح "مكتمل" دون تحقق API فعلي للمسارات الحرجة. 
