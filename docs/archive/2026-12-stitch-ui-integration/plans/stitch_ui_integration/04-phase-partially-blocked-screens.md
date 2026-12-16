# المرحلة `P4` — تضمين وإعادة هيكلة الشاشات المحجوبة جزئيًا (`Partially Blocked`: `SCR-009`, `SCR-011`)

- **الحالة:** `Approved / معتمدة`
- **تاريخ الاعتماد:** 2026-12-11
- **التحقق:** نجاح 53 اختبارًا في `flutter test`، ونجاح `flutter analyze` على مجلدي P4 وموجّه التطبيق دون ملاحظات. أظهر التحليل الشامل للمستودع 7 ملاحظات معلوماتية في ملفات خارج نطاق P4.

- **المرجع الرئيسي:** [`docs/stitch_ui_integration_impl_plan.md`](../../stitch_ui_integration_impl_plan.md)
- **المصادر المعمارية:** [`docs/ux/04-navigation-and-flows.md`](../../ux/04-navigation-and-flows.md) (`UX-JNY-006`, `UX-JNY-007`)، [`docs/ux/05-screen-specifications.md`](../../ux/05-screen-specifications.md)

---

## تفاصيل المهام

### `P4-01` — تضمين وإعادة هيكلة شاشة المدفوعات والاسترداد (`SCR-009`)

1. **المشكلة التي تحلها:** ملف `flutter_ux_scr_009.dart` يكرر الـ Shell والألوان، ويتطلب عزلًا دقيقًا لإجراء `AllocatePayment` المحجوب (`GAP-009`) وإيضاح أثر `GAP-015` على دور `Cashier` مع توليد/قفل `idempotency_key`.
2. **الهدف الذي تحققه:** نقل `PaymentsAllocationScreen` إلى `lib/ui/screens/payments/payments_screen.dart` داخل `AppShell` مع كامل الضوابط المالية (`NFR-003`, `NFR-004`).
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/payments/payments_screen.dart` ومكوناتها الفرعية (`payment_form_card.dart`, `refund_panel.dart`).
   - **لا يشمل:** استدعاءات API الفعلية.
4. **خطوات التنفيذ:**
   1. إزالة `PaymentsNavigationSidebar`, `PaymentsTopUtilityBar`, و`*Palette` من `flutter_ux_scr_009.dart`.
   2. استخدام `SalesMonetaryField` و`SalesNumericText` وعزل `dir="ltr"` للمبالغ ومعرفات الدفع.
   3. تعطيل زر `AllocatePayment` صراحةً مع `SalesNoticeBanner` يشرح الحجب (`GAP-009`) وعرض تنبيه `GAP-015` عند الاقتضاء.
   4. إضافة توليد `idempotency_key` لكل محاولة دفع جديدة مع قفله أثناء الإرسال، وربط العودة إلى `/invoices`.
5. **الاعتماديات:** `P1` (اعتماد المرحلة)، `P3-05`.
6. **ملاحظة التوازي:** آمنة للتوازي مع `P4-02` في مجلد `lib/ui/screens/payments/`.
7. **معايير القبول:**
   - [x] زر `AllocatePayment` معطل وموضح بشارة/تنبيه `GAP-009` دون كسر تدفق تسجيل الدفع أو الاسترداد.
   - [x] تتحقق الواجهة من `amount > 0` و`refund <= refundable balance`.
   - [x] نجاح `flutter analyze lib/ui/screens/payments/`.

---

### `P4-02` — تضمين وإعادة هيكلة شاشة مرتجعات المبيعات (`SCR-011`)

1. **المشكلة التي تحلها:** ملف `flutter_ux_scr_011.dart` يكرر الـ Shell والألوان ويحتاج إلى دمج مع `AppShell` مع عزل إجراء `RejectReturn` المحجوب (`GAP-008`) وعرض مسار الحالات الأربع (`Requested -> Approved -> Inspected -> Completed`).
2. **الهدف الذي تحققه:** نقل `SalesReturnsScreen` إلى `lib/ui/screens/returns/sales_returns_screen.dart` داخل `AppShell`.
3. **نطاق المهمة:**
   - **يشمل:** `lib/ui/screens/returns/sales_returns_screen.dart` ومكوناتها الفرعية (`return_lifecycle_stepper.dart`).
   - **لا يشمل:** استدعاءات API الفعلية.
4. **خطوات التنفيذ:**
   1. إزالة `ReturnsNavigationSidebar`, `ReturnsTopUtilityBar`, و`*Palette` من `flutter_ux_scr_011.dart`.
   2. بناء Stepper/شريط مراحل يوضح الانتقال (`Requested -> Approved -> Inspected -> Completed`) وإشعار توليد `CreditNote` تلقائيًا عند الاكتمال.
   3. تعطيل زر `RejectReturn` مع إشعار يوضح تعارض الصلاحيات (`GAP-008`: `sales.modify` مقابل `sales.approve`).
   4. ربط الانتقال إلى `/invoices` (`SCR-008`) لعرض الإشعار الدائن الناتج.
5. **الاعتماديات:** `P1` (اعتماد المرحلة)، `P3-05`.
6. **ملاحظة التوازي:** آمنة للتوازي مع `P4-01` في مجلد `lib/ui/screens/returns/`.
7. **معايير القبول:**
   - [x] يعرض Stepper المراحل الأربع بأيقونات ونصوص (`WCAG 1.4.1`) وإشعار `CreditNote` التلقائي عند `Completed`.
   - [x] إجراء `RejectReturn` معطل وموثق بوضوح (`GAP-008`).
   - [x] نجاح `flutter analyze lib/ui/screens/returns/`.
