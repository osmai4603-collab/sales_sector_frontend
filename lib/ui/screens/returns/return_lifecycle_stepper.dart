import 'package:flutter/material.dart';

import '../../../core/themes/design_tokens.dart';

enum SalesReturnStage { requested, approved, inspected, completed, rejected }

class ReturnLifecycleStepper extends StatelessWidget {
  const ReturnLifecycleStepper({
    super.key,
    required this.stage,
    required this.isArabic,
  });

  final SalesReturnStage stage;
  final bool isArabic;

  static const _icons = [
    Icons.assignment_outlined,
    Icons.verified_outlined,
    Icons.fact_check_outlined,
    Icons.check_circle_outline,
  ];

  List<String> get _labels => isArabic
      ? const ['مطلوب', 'معتمد', 'تم الفحص', 'مكتمل']
      : const ['Requested', 'Approved', 'Inspected', 'Completed'];

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    if (stage == SalesReturnStage.rejected) {
      return Semantics(
        container: true,
        label: isArabic ? 'المرتجع مرفوض نهائيًا' : 'Return rejected',
        child: _StageItem(
          label: isArabic ? 'مرفوض' : 'Rejected',
          icon: Icons.cancel_outlined,
          isCurrent: true,
          isComplete: false,
          isArabic: isArabic,
        ),
      );
    }
    final currentIndex = stage.index;
    final compact = MediaQuery.sizeOf(context).width < 600;

    return Semantics(
      container: true,
      label: isArabic ? 'مراحل المرتجع' : 'Return lifecycle stages',
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var index = 0; index < _labels.length; index++) ...[
                  _StageItem(
                    label: _labels[index],
                    icon: _icons[index],
                    isCurrent: index == currentIndex,
                    isComplete: index < currentIndex,
                    isArabic: isArabic,
                  ),
                  if (index < _labels.length - 1)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: tokens.spacing.medium,
                      ),
                      child: Container(
                        width: 2,
                        height: tokens.spacing.medium,
                        color: tokens.colors.borderDefault,
                      ),
                    ),
                ],
              ],
            )
          : Row(
              children: [
                for (var index = 0; index < _labels.length; index++) ...[
                  Expanded(
                    child: _StageItem(
                      label: _labels[index],
                      icon: _icons[index],
                      isCurrent: index == currentIndex,
                      isComplete: index < currentIndex,
                      isArabic: isArabic,
                    ),
                  ),
                  if (index < _labels.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        margin: EdgeInsets.only(bottom: tokens.spacing.large),
                        color: index < currentIndex
                            ? tokens.colors.successFg
                            : tokens.colors.borderDefault,
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}

class _StageItem extends StatelessWidget {
  const _StageItem({
    required this.label,
    required this.icon,
    required this.isCurrent,
    required this.isComplete,
    required this.isArabic,
  });

  final String label;
  final IconData icon;
  final bool isCurrent;
  final bool isComplete;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final color = isCurrent || isComplete
        ? tokens.colors.successFg
        : tokens.colors.textSecondary;
    final textStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: color,
      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
    );
    final status = isCurrent
        ? (isArabic ? 'المرحلة الحالية' : 'Current stage')
        : isComplete
        ? (isArabic ? 'مكتمل' : 'Complete')
        : (isArabic ? 'قادم' : 'Upcoming');

    return Semantics(
      container: true,
      label: '$label. $status',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 28, color: color),
                if (isComplete)
                  PositionedDirectional(
                    end: -5,
                    bottom: -3,
                    child: Icon(Icons.check, size: 14),
                  ),
              ],
            ),
            SizedBox(height: tokens.spacing.extraSmall),
            Text(
              label,
              textAlign: TextAlign.center,
              style: textStyle,
              softWrap: true,
            ),
          ],
        ),
      ),
    );
  }
}
