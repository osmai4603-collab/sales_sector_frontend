import 'package:flutter/material.dart';

import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_status_badge.dart';
import 'order_models.dart';

class OrderApprovalsPanel extends StatelessWidget {
  const OrderApprovalsPanel({
    super.key,
    required this.approvals,
    required this.currentUserId,
    required this.onApprove,
  });

  final List<SalesOrderApprovalData> approvals;
  final String currentUserId;
  final ValueChanged<SalesOrderApprovalData> onApprove;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      padding: EdgeInsets.all(tokens.spacing.medium),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border.all(color: tokens.colors.borderDefault),
        borderRadius: tokens.radii.controlRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isArabic ? 'الاعتمادات المطلوبة' : 'Required approvals',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SalesStatusBadge(
                label: 'SoD',
                tone: SalesStatusTone.info,
                dense: true,
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.small),
          if (approvals.isEmpty)
            Text(
              isArabic
                  ? 'لا توجد اعتمادات مطلوبة لهذا الأمر.'
                  : 'No approvals are required for this order.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (var index = 0; index < approvals.length; index++) ...[
              if (index > 0) SizedBox(height: tokens.spacing.small),
              _ApprovalItem(
                approval: approvals[index],
                currentUserId: currentUserId,
                onApprove: onApprove,
              ),
            ],
        ],
      ),
    );
  }
}

class _ApprovalItem extends StatelessWidget {
  const _ApprovalItem({
    required this.approval,
    required this.currentUserId,
    required this.onApprove,
  });

  final SalesOrderApprovalData approval;
  final String currentUserId;
  final ValueChanged<SalesOrderApprovalData> onApprove;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isRequester = currentUserId == approval.requestedBy;
    final isPending = approval.status == OrderApprovalStatus.pending;
    final canApprove = isPending && !isRequester;
    final typeCode = approval.type == OrderApprovalType.discount
        ? 'DISCOUNT'
        : 'CREDIT';
    final sodExplanation = isArabic
        ? 'لا يمكنك اعتماد طلب أنشأته أنت (فصل المهام).'
        : 'You cannot approve a request you submitted (segregation of duties).';
    final statusLabel = switch (approval.status) {
      OrderApprovalStatus.pending =>
        isArabic ? 'بانتظار الاعتماد' : 'Pending',
      OrderApprovalStatus.approved => isArabic ? 'معتمد' : 'Approved',
      OrderApprovalStatus.rejected => isArabic ? 'مرفوض' : 'Rejected',
    };
    final statusTone = switch (approval.status) {
      OrderApprovalStatus.pending => SalesStatusTone.warning,
      OrderApprovalStatus.approved => SalesStatusTone.success,
      OrderApprovalStatus.rejected => SalesStatusTone.danger,
    };

    return Container(
      padding: EdgeInsets.all(tokens.spacing.smallMedium),
      decoration: BoxDecoration(
        color: tokens.colors.bgSubtle,
        borderRadius: tokens.radii.controlRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: tokens.spacing.small,
            runSpacing: tokens.spacing.small,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: tokens.spacing.small,
                children: [
                  Chip(
                    label: Text(typeCode),
                    visualDensity: VisualDensity.compact,
                    labelStyle: Theme.of(context).textTheme.labelSmall,
                    side: BorderSide(color: tokens.colors.borderDefault),
                  ),
                  Text(
                    approval.title(isArabic),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              SalesStatusBadge(
                label: statusLabel,
                tone: statusTone,
                dense: true,
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.extraSmall),
          Wrap(
            spacing: tokens.spacing.small,
            children: [
              Text(
                isArabic ? 'طالب الاعتماد:' : 'Requested by:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                approval.requesterName(isArabic),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  approval.requestedAt,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (isRequester && isPending) ...[
            SizedBox(height: tokens.spacing.small),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: tokens.statusForeground(SalesStatusTone.warning),
                ),
                SizedBox(width: tokens.spacing.extraSmall),
                Expanded(
                  child: Text(
                    sodExplanation,
                    key: ValueKey('sod-explanation-${approval.id}'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tokens.statusForeground(SalesStatusTone.warning),
                    ),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: tokens.spacing.small),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Tooltip(
              message: isRequester ? sodExplanation : '',
              child: OutlinedButton.icon(
                key: ValueKey('approve-${approval.id}'),
                onPressed: canApprove ? () => onApprove(approval) : null,
                icon: const Icon(Icons.verified_outlined),
                label: Text(
                  isArabic ? 'اعتماد $typeCode' : 'Approve $typeCode',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
