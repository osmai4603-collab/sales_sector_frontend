# تدقيق إمكانية الوصول وRTL والاستجابة (Accessibility & RTL Audit)

## 1. نطاق الانطباق المعياري (`Applicability`)

- **`Flutter Web`:** تخضع الواجهة مباشرةً لمعايير **`W3C WCAG 2.2 Level AA`** (`1.4.1`, `1.4.3`, `1.4.4`, `1.4.10`, `1.4.11`, `2.4.7`, `2.4.11`, `2.5.8`).
- **`Flutter Native (Android / iOS / Desktop)`:** تخضع لتفسير **`WCAG2ICT`** الإرشادي + توصيات المنصات (`Android 48×48 dp`, `iOS 44×44 pt`).
- **`SC 1.4.12 Text Spacing`:** `Not Applicable` على تطبيقات Flutter الأصلية غير المعتمدة على Markup (`WCAG2ICT`).

---

## 2. نتائج قياس التباين اللوني (`E4 — color-contrast-auditor v1.0.0`)

تم فحص **32 زوجًا لونيًا** من `SalesColors.light` و`SalesColors.dark` عبر جسر `check_contrast_bridge.py`:

| الزوج اللوني | الوضع الفاتح (`Ratio / Status`) | الوضع الداكن (`Ratio / Status`) | المعيار |
| :--- | :---: | :---: | :--- |
| `textPrimary` على `bgSurface` | `15.80:1` — **Pass** | `15.89:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `textPrimary` على `bgCanvas` | `14.84:1` — **Pass** | `17.39:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `textSecondary` على `bgSurface` | `6.39:1` — **Pass** | `5.94:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `textSecondary` على `bgSubtle` | `5.68:1` — **Pass** | `5.23:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `onActionPrimary` على `actionPrimary` | `5.19:1` — **Pass** | `6.11:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `actionPrimary` على `bgSurface` | `5.19:1` — **Pass** | `5.58:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `successFg` على `successBg` | `6.64:1` — **Pass** | `7.86:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `warningFg` على `warningBg` | `6.58:1` — **Pass** | `8.14:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `dangerFg` على `dangerBg` | `6.86:1` — **Pass** | `6.64:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `infoFg` على `infoBg` | `6.68:1` — **Pass** | `7.92:1` — **Pass** | `SC 1.4.3 (4.5:1)` |
| `borderControl` على `bgSurface` | `3.32:1` — **Pass** | `3.77:1` — **Pass** | `SC 1.4.11 (3.0:1)` |
| `focusRing` على `bgSurface` | `7.59:1` — **Pass** | `8.89:1` — **Pass** | `SC 1.4.11 (3.0:1)` |
| `borderDefault` على `bgSurface` | `1.45:1` — **Fail** *(إن استُخدم لحدود تحكم)* | `1.42:1` — **Fail** *(إن استُخدم لحدود تحكم)* | `SC 1.4.11 (3.0:1)` — رُصد في `UID-007` |

---

## 3. اختبارات `Flutter AccessibilityGuideline` المنفذة فعليًا (`E3/E4`)

تم تشغيل المعايير الأربعة عبر `flutter test` على الشاشات العشر في بيئة `1280×800`:

- **`androidTapTargetGuideline` (`48×48 dp`):** **PASS** على جميع الشاشات العشر. *(ملاحظة `E1`: زر نسخ `correlationId` في `SalesNoticeBanner` بحجم `28×28` لا يظهر إلا عند وجود `correlationId` — مسجل في `UID-011`).*
- **`iOSTapTargetGuideline` (`44×44 pt`):** **PASS** على جميع الشاشات العشر.
- **`labeledTapTargetGuideline`:** **PASS** على جميع الشاشات العشر.
- **`textContrastGuideline`:** **PASS** في كل من `ThemeMode.light` و`ThemeMode.dark` المستقرين.

---

## 4. نتائج الاستجابة (`Reflow 320px`) وتكبير النص (`200%`) و`RTL`

| الشاشة | `1280×800` | `360×800` | `320×568` (`Reflow`) | `360×800` (`TextScaler 2.0`) | دعم `RTL` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `ReportsScreen` | سليم | سليم | **فشل (`16px` أسفل — `UID-002`)** | **فشل (`10px` يمين في TopBar — `UID-005`)** | سليم |
| `CustomersScreen` | سليم | سليم | سليم | **فشل (`43px` أسفل — `UID-006`)** | سليم |
| `ProductCatalogScreen` | سليم | سليم | **فشل (`68px` أسفل — `UID-003`)** | **فشل (`433px` أسفل — `UID-003`)** | ملاحظة موضع الدرج (`UID-008`) |
| `PricingSimulatorScreen` | سليم | **فشل (`356px` يمين — `UID-001`)** | سليم *(في الاختبار)* | **فشل (`260px` أسفل + `4px` يمين — `UID-006`)** | سليم |
| `QuotationsScreen` | سليم | سليم | **فشل (`15px` يمين — `UID-004`)** | سليم | نص فراغ إنجليزي (`UID-009`) |
| `SalesOrdersScreen` | سليم | سليم | سليم | سليم | نصوص فراغ/خطأ إنجليزية (`UID-009`) |
| `DeliveryRecordingScreen` | سليم | سليم | سليم | سليم | سليم |
| `InvoicingScreen` | سليم | سليم | سليم | سليم | سليم *(ملاحظة عرض الجدول `UID-012`)* |
| `PaymentsScreen` | سليم | سليم | سليم | **فشل (`76px` يمين — `UID-006`)** | سليم |
| `SalesReturnsScreen` | سليم | سليم | سليم | سليم | `Positioned(right: -5)` (`UID-010`) |
