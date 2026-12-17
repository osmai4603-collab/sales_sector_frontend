import 'package:flutter/material.dart';

import '../../core/themes/design_tokens.dart';
import '../state/app_ui_state_controller.dart';

class AppTopUtilityBar extends StatelessWidget {
  const AppTopUtilityBar({
    super.key,
    required this.uiState,
    required this.onMenuPressed,
    this.tenantId = '',
    this.companyId = '',
  });

  final AppUiStateController uiState;
  final VoidCallback onMenuPressed;
  final String tenantId;
  final String companyId;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = uiState.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: SalesLayout.utilityBarHeight,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spacing.smallMedium,
      ),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: Border(bottom: BorderSide(color: tokens.colors.borderDefault)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < SalesLayout.compactBreakpoint;
          return Row(
            children: [
              IconButton(
                tooltip: isArabic ? 'القائمة' : 'Menu',
                onPressed: onMenuPressed,
                icon: const Icon(Icons.menu),
              ),
              if (!compact) ...[
                SizedBox(width: tokens.spacing.small),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: isArabic,
                    child: Row(
                      children: [
                        Text(
                          isArabic
                              ? 'المستأجر: $tenantId'
                              : 'Tenant: $tenantId',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: tokens.spacing.small,
                          ),
                          child: Text(
                            '·',
                            style: TextStyle(
                              color: tokens.colors.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          isArabic
                              ? 'الشركة: $companyId'
                              : 'Company: $companyId',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ] else
                const Spacer(),
              if (!compact)
                TextButton(
                  onPressed: uiState.toggleLocale,
                  child: Text(isArabic ? 'English' : 'العربية'),
                ),
              if (!compact)
                IconButton(
                  tooltip: isArabic ? 'تبديل المظهر' : 'Toggle theme',
                  onPressed: uiState.toggleTheme,
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                )
              else
                PopupMenuButton<String>(
                  tooltip: isArabic ? 'الإعدادات' : 'Settings',
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'locale',
                      child: Text(isArabic ? 'English' : 'العربية'),
                    ),
                    PopupMenuItem(
                      value: 'theme',
                      child: Text(isArabic ? 'تبديل المظهر' : 'Toggle theme'),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'locale') {
                      uiState.toggleLocale();
                    } else {
                      uiState.toggleTheme();
                    }
                  },
                  icon: const Icon(Icons.more_vert),
                ),
              PopupMenuButton<String>(
                tooltip: isArabic ? 'المستخدم والجلسة' : 'User and session',
                itemBuilder: (context) => [
                  PopupMenuItem(
                    enabled: false,
                    child: Text(isArabic ? 'مدير المبيعات' : 'Sales Manager'),
                  ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Text('تسجيل الخروج / Logout'),
                  ),
                ],
                onSelected: (_) {},
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: tokens.colors.bgSubtle,
                  child: Text(
                    isArabic ? 'م' : 'SM',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: tokens.colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
