enum OrderApprovalType { discount, credit }

enum OrderApprovalStatus { pending, approved, rejected }

class SalesOrderLineData {
  const SalesOrderLineData({
    required this.sku,
    required this.nameEn,
    required this.nameAr,
    required this.quantity,
    required this.unitPrice,
    required this.taxAmount,
    required this.lineTotal,
  });

  final String sku;
  final String nameEn;
  final String nameAr;
  final int quantity;
  final double unitPrice;
  final double taxAmount;
  final double lineTotal;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
}

class SalesOrderApprovalData {
  const SalesOrderApprovalData({
    required this.id,
    required this.type,
    required this.status,
    required this.requestedBy,
    required this.requesterNameEn,
    required this.requesterNameAr,
    required this.requestedAt,
    required this.titleEn,
    required this.titleAr,
  });

  final String id;
  final OrderApprovalType type;
  final OrderApprovalStatus status;
  final String requestedBy;
  final String requesterNameEn;
  final String requesterNameAr;
  final String requestedAt;
  final String titleEn;
  final String titleAr;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String requesterName(bool isArabic) =>
      isArabic ? requesterNameAr : requesterNameEn;

  SalesOrderApprovalData copyWith({OrderApprovalStatus? status}) {
    return SalesOrderApprovalData(
      id: id,
      type: type,
      status: status ?? this.status,
      requestedBy: requestedBy,
      requesterNameEn: requesterNameEn,
      requesterNameAr: requesterNameAr,
      requestedAt: requestedAt,
      titleEn: titleEn,
      titleAr: titleAr,
    );
  }
}

class SalesOrderData {
  const SalesOrderData({
    required this.id,
    required this.orderNumber,
    required this.customerNameEn,
    required this.customerNameAr,
    required this.orderStatus,
    required this.fulfillmentStatus,
    required this.invoicingStatus,
    required this.paymentStatus,
    required this.invoicingPolicy,
    required this.version,
    required this.currency,
    required this.subtotal,
    required this.taxTotal,
    required this.total,
    required this.creditBlocked,
    required this.lines,
    required this.approvals,
  });

  final String id;
  final String orderNumber;
  final String customerNameEn;
  final String customerNameAr;
  final String orderStatus;
  final String fulfillmentStatus;
  final String invoicingStatus;
  final String paymentStatus;
  final String invoicingPolicy;
  final int version;
  final String currency;
  final double subtotal;
  final double taxTotal;
  final double total;
  final bool creditBlocked;
  final List<SalesOrderLineData> lines;
  final List<SalesOrderApprovalData> approvals;

  String customerName(bool isArabic) =>
      isArabic ? customerNameAr : customerNameEn;

  bool get canCancel =>
      orderStatus.toLowerCase() != 'cancelled' &&
      fulfillmentStatus.toLowerCase() == 'not started' &&
      invoicingStatus.toLowerCase() == 'not invoiced' &&
      paymentStatus.toLowerCase() == 'unpaid';

  bool get canConfirm =>
      orderStatus.toLowerCase() == 'pending' &&
      !creditBlocked &&
      approvals.every(
        (approval) => approval.status == OrderApprovalStatus.approved,
      );

  SalesOrderData copyWith({
    String? orderStatus,
    int? version,
    List<SalesOrderApprovalData>? approvals,
  }) {
    return SalesOrderData(
      id: id,
      orderNumber: orderNumber,
      customerNameEn: customerNameEn,
      customerNameAr: customerNameAr,
      orderStatus: orderStatus ?? this.orderStatus,
      fulfillmentStatus: fulfillmentStatus,
      invoicingStatus: invoicingStatus,
      paymentStatus: paymentStatus,
      invoicingPolicy: invoicingPolicy,
      version: version ?? this.version,
      currency: currency,
      subtotal: subtotal,
      taxTotal: taxTotal,
      total: total,
      creditBlocked: creditBlocked,
      lines: lines,
      approvals: approvals ?? this.approvals,
    );
  }

  factory SalesOrderData.sample({String? id}) => SalesOrderData(
    id: id?.isNotEmpty == true ? id! : 'order-00184',
    orderNumber: 'SO-2026-00184',
    customerNameEn: 'Al-Nukhba Trading & Contracting Co.',
    customerNameAr: 'شركة النخبة للتجارة والمقاولات',
    orderStatus: 'Pending',
    fulfillmentStatus: 'Not Started',
    invoicingStatus: 'Not Invoiced',
    paymentStatus: 'Unpaid',
    invoicingPolicy: 'DELIVERED',
    version: 3,
    currency: 'YER',
    subtotal: 115000,
    taxTotal: 5550,
    total: 120550,
    creditBlocked: true,
    lines: const [
      SalesOrderLineData(
        sku: 'SKU-1042',
        nameEn: 'Standard Industrial Controller',
        nameAr: 'وحدة تحكم صناعية قياسية',
        quantity: 2,
        unitPrice: 45000,
        taxAmount: 4500,
        lineTotal: 94500,
      ),
      SalesOrderLineData(
        sku: 'SRV-2010',
        nameEn: 'Installation & Calibration Service',
        nameAr: 'خدمة التركيب والمعايرة',
        quantity: 2,
        unitPrice: 12500,
        taxAmount: 1050,
        lineTotal: 26050,
      ),
    ],
    approvals: const [
      SalesOrderApprovalData(
        id: 'APR-001',
        type: OrderApprovalType.discount,
        status: OrderApprovalStatus.pending,
        requestedBy: 'user-02',
        requesterNameEn: 'Ahmed Al-Salahi',
        requesterNameAr: 'أحمد الصلاحي',
        requestedAt: '2026-12-10',
        titleEn: 'Discount exceeds the allowed limit (12%)',
        titleAr: 'خصم يتجاوز الحد المسموح (12%)',
      ),
      SalesOrderApprovalData(
        id: 'APR-002',
        type: OrderApprovalType.credit,
        status: OrderApprovalStatus.pending,
        requestedBy: 'user-01',
        requesterNameEn: 'Sales Manager',
        requesterNameAr: 'مدير المبيعات',
        requestedAt: '2026-12-10',
        titleEn: 'Customer credit limit review',
        titleAr: 'مراجعة السقف الائتماني للعميل',
      ),
    ],
  );
}
