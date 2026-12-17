# جرد الشاشات والمسارات (Screen & Component Inventory)

تم حصر جميع المسارات والشاشات والتبويبات والأدراج والنوافذ المنبثقة انطلاقًا من [app_router.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/routes/app_router.dart) و[navigation_items.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/ui/layouts/navigation_items.dart) ومجلد `lib/ui/screens/`.

| Screen ID | Screen Name | Route | Screen File | Components | Screen Type | Audit Status | Findings |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| `SYS-00` | `AppShell` (`Sidebar` + `TopUtilityBar`) | `ShellRoute` | `lib/ui/layouts/app_shell.dart` | `AppSidebar`, `AppTopUtilityBar`, `GlobalErrorAlertBanner`, `SessionScopeGuard` | Layout Shell | Audited (`E1+E2+E3`) | `1` (`UID-005`) |
| `SYS-01` | `Unauthenticated` | `/unauthenticated` | `lib/ui/routes/app_router.dart` | `Scaffold`, `Text` | Guard Fallback | Audited (`E1`) | `0` |
| `SYS-02` | `SessionExpiredModalOverlay` & `DirtyFormGuard` | Overlay / Dialog | `lib/ui/widgets/session_expired_modal.dart`, `dirty_form_guard.dart` | `Card`, `AlertDialog`, `FilledButton` | Modal / Dialog | Audited (`E1`) | `1` (`UID-014`) |
| `SCR-01` | `ReportsScreen` (3 تبويبات) | `/reports` | `lib/ui/screens/reports/reports_screen.dart` | `TabBar`, `SalesSummaryTab`, `FulfillmentBacklogTab`, `CommercialAgingTab`, `DataTable`, `SalesNoticeBanner` | Dashboard / Tabs | Audited (`E1+E2+E3+E4`) | `1` (`UID-002`) |
| `SCR-02` | `CustomersScreen` + `CreateCustomerDrawer` | `/customers`, `/customers/:id` | `lib/ui/screens/customers/customers_screen.dart` | `_CustomerList`, `CustomerProfileCard`, `CreateCustomerDrawer`, `SalesNoticeBanner` | Master-Detail + Drawer | Audited (`E1+E2+E3+E4`) | `3` (`UID-006`, `UID-013`, `UID-014`) |
| `SCR-03` | `ProductCatalogScreen` + `CreateProductDrawer` | `/products`, `/products/:id` | `lib/ui/screens/catalog/product_catalog_screen.dart` | `ListView`, `ProductDetailPanel`, `CreateProductDrawer`, `SalesStatusBadge` | Master-Detail + Drawer | Audited (`E1+E2+E3+E4`) | `3` (`UID-003`, `UID-008`, `UID-009`) |
| `SCR-04` | `PricingSimulatorScreen` | `/pricing-simulator` | `lib/ui/screens/pricing/pricing_simulator_screen.dart` | `DropdownButtonFormField`, `PricingLineGrid`, `PricingSummaryCard`, `SalesMonetaryField` | Interactive Calculator | Audited (`E1+E2+E3+E4`) | `2` (`UID-001`, `UID-006`) |
| `SCR-05` | `QuotationsScreen` | `/quotations` | `lib/ui/screens/quotations/quotations_screen.dart` | `ChoiceChip`, `ListView`, `SalesStatusBadge`, `SalesActionButton` | List + Editor | Audited (`E1+E2+E3+E4`) | `3` (`UID-004`, `UID-009`, `UID-014`) |
| `SCR-06` | `SalesOrdersScreen` | `/orders` | `lib/ui/screens/orders/sales_orders_screen.dart` | `OrderStatusStrip`, `OrderLinesTable`, `OrderApprovalsPanel`, `_CreateOrderDialog` | Workspace + Approvals | Audited (`E1+E2+E3+E4`) | `2` (`UID-007`, `UID-009`) |
| `SCR-07` | `DeliveryRecordingScreen` | `/deliveries/new` | `lib/ui/screens/deliveries/delivery_recording_screen.dart` | `SalesConfirmDialog`, `SalesMonetaryField`, `SalesNoticeBanner` | Transactional Form | Audited (`E1+E2+E3+E4`) | `0` |
| `SCR-08` | `InvoicingScreen` | `/invoices` | `lib/ui/screens/invoicing/invoicing_screen.dart` | `_InvoiceList`, `_InvoiceHeader`, `AlertDialog` (Credit/Debit Note) | List + Detail + Dialog | Audited (`E1+E2+E3+E4`) | `1` (`UID-012`) |
| `SCR-09` | `PaymentsScreen` (3 تبويبات) | `/payments` | `lib/ui/screens/payments/payments_screen.dart` | `_PaymentHistory`, `PaymentFormCard`, `_AllocationPanel`, `RefundPanel` | Master-Detail + Forms | Audited (`E1+E2+E3+E4`) | `1` (`UID-006`) |
| `SCR-10` | `SalesReturnsScreen` | `/returns` | `lib/ui/screens/returns/sales_returns_screen.dart` | `_ReturnList`, `ReturnLifecycleStepper`, `SalesActionButton`, `SalesNoticeBanner` | Lifecycle Workspace | Audited (`E1+E2+E3+E4`) | `1` (`UID-010`) |

> **ملاحظة:** الملف [sales_home_screen.dart](file:///home/osm/StudioProjects/cashflow_system/sales_sector_frontend/lib/app/sales_home_screen.dart) هو شاشة تمهيدية (`Starter workspace`) غير مربوطة في `AppRouter` ولا تظهر في مسارات التطبيق الفعلية.
