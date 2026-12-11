import 'package:flutter/material.dart';

import '../core/di/injection.dart';
import '../core/network/network_config.dart';
import '../core/themes/sales_theme.dart';
import '../core/widgets/sales_widgets.dart';

/// Starter workspace that proves the core foundation is wired: DI, theme,
/// localisation, RTL and the network configuration.
class SalesHomeScreen extends StatelessWidget {
  const SalesHomeScreen({
    super.key,
    required this.theme,
    required this.locale,
    required this.onToggleLocale,
    required this.onToggleTheme,
  });

  final SalesTheme theme;
  final Locale locale;
  final VoidCallback onToggleLocale;
  final ValueChanged<bool> onToggleTheme;

  bool get _isArabic => locale.languageCode == 'ar';

  static const _modules = <_ModuleItem>[
    _ModuleItem(
      icon: Icons.people_outline,
      arabic: 'العملاء',
      english: 'Customers',
    ),
    _ModuleItem(
      icon: Icons.inventory_2_outlined,
      arabic: 'المنتجات',
      english: 'Products',
    ),
    _ModuleItem(
      icon: Icons.request_quote_outlined,
      arabic: 'عروض الأسعار',
      english: 'Quotations',
    ),
    _ModuleItem(
      icon: Icons.receipt_long_outlined,
      arabic: 'أوامر البيع',
      english: 'Sales orders',
    ),
    _ModuleItem(
      icon: Icons.local_shipping_outlined,
      arabic: 'التسليمات',
      english: 'Deliveries',
    ),
    _ModuleItem(
      icon: Icons.description_outlined,
      arabic: 'الفواتير',
      english: 'Invoices',
    ),
    _ModuleItem(
      icon: Icons.payments_outlined,
      arabic: 'المدفوعات',
      english: 'Payments',
    ),
    _ModuleItem(
      icon: Icons.assignment_return_outlined,
      arabic: 'المرتجعات',
      english: 'Returns',
    ),
    _ModuleItem(
      icon: Icons.analytics_outlined,
      arabic: 'التقارير',
      english: 'Reports',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final spacing = theme.spacing;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isArabic ? 'نظام المبيعات' : 'Sales Sector'),
        actions: [
          TextButton.icon(
            onPressed: onToggleLocale,
            icon: const Icon(Icons.translate, size: 18),
            label: Text(_isArabic ? 'English' : 'العربية'),
          ),
          IconButton(
            tooltip: _isArabic ? 'تبديل المظهر' : 'Toggle theme',
            onPressed: () =>
                onToggleTheme(Theme.of(context).brightness == Brightness.dark),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          SizedBox(width: spacing.small),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              padding: EdgeInsets.all(spacing.largeMedium),
              children: [
                _WelcomeBanner(isArabic: _isArabic),
                SizedBox(height: spacing.largeMedium),
                _StatusRow(isArabic: _isArabic),
                SizedBox(height: spacing.large),
                Text(
                  _isArabic ? 'وحدات النظام' : 'System modules',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: spacing.small),
                Text(
                  _isArabic
                      ? 'اختر وحدة للبدء في ربط الواجهات بمسارات الـ API.'
                      : 'Pick a module to start wiring screens to the API.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: spacing.medium),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 900
                        ? 3
                        : constraints.maxWidth >= 600
                        ? 2
                        : 1;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _modules.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: spacing.medium,
                        mainAxisSpacing: spacing.medium,
                        mainAxisExtent: 104,
                      ),
                      itemBuilder: (context, index) {
                        final module = _modules[index];
                        return _ModuleCard(
                          module: module,
                          isArabic: _isArabic,
                          onTap: () {
                            final name = _isArabic
                                ? module.arabic
                                : module.english;
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _isArabic
                                        ? 'وحدة $name جاهزة للربط بواجهات الـ API.'
                                        : '$name is ready to be wired to the API.',
                                  ),
                                ),
                              );
                          },
                        );
                      },
                    );
                  },
                ),
                SizedBox(height: spacing.large),
                Text(
                  _isArabic
                      ? 'تمت تهيئة التطبيق بنجاح: إدارة الاعتماديات، الثيم، الترجمة، والشبكة جاهزون.'
                      : 'App initialised successfully: dependency injection, theme, localisation and networking are ready.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.all(tokens.spacing.largeMedium),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        borderRadius: tokens.radii.controlRadius,
        border: Border.all(color: tokens.colors.borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.colors.infoBg,
              borderRadius: BorderRadius.circular(tokens.radii.medium),
            ),
            child: Icon(
              Icons.insights_outlined,
              size: 20,
              color: tokens.colors.infoFg,
            ),
          ),
          SizedBox(width: tokens.spacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'مرحباً بك في منصة المبيعات'
                      : 'Welcome to the sales platform',
                  style: textTheme.displaySmall,
                ),
                SizedBox(height: tokens.spacing.extraSmall),
                Text(
                  isArabic
                      ? 'واجهة تشغيلية لإدارة دورة البيع من العميل حتى التحصيل، مبنية على حزمة sales_api.'
                      : 'An operational UI covering the order-to-cash cycle, powered by the sales_api package.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.colors.textSecondary,
                  ),
                ),
                SizedBox(height: tokens.spacing.smallMedium),
                SalesStatusBadge(
                  label: isArabic ? 'جاهز' : 'Ready',
                  tone: SalesStatusTone.success,
                  dense: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.isArabic});

  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final baseUrl = sl<NetworkConfig>().baseUrl;
    final statuses = [
      (Icons.dns_outlined, isArabic ? 'الخادم' : 'Server', baseUrl),
      (
        Icons.language_outlined,
        isArabic ? 'اللغة' : 'Language',
        isArabic ? 'العربية (RTL)' : 'English (LTR)',
      ),
      (
        Icons.check_circle_outline,
        isArabic ? 'الحالة' : 'Status',
        isArabic ? 'جاهز' : 'Ready',
      ),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final status in statuses)
          _StatusChip(icon: status.$1, label: status.$2, value: status.$3),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.smallMedium,
        vertical: tokens.spacing.smallMedium,
      ),
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        borderRadius: tokens.radii.controlRadius,
        border: Border.all(color: tokens.colors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: tokens.colors.textSecondary),
          SizedBox(width: tokens.spacing.small),
          Text(
            '$label: ',
            style: textTheme.labelMedium?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: textTheme.labelMedium?.copyWith(
                color: tokens.colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.isArabic,
    required this.onTap,
  });

  final _ModuleItem module;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: tokens.colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: tokens.radii.controlRadius,
        side: BorderSide(color: tokens.colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.medium),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tokens.colors.bgSubtle,
                  borderRadius: BorderRadius.circular(tokens.radii.medium),
                ),
                child: Icon(module.icon, color: tokens.colors.textSecondary),
              ),
              SizedBox(width: tokens.spacing.smallMedium),
              Expanded(
                child: Text(
                  isArabic ? module.arabic : module.english,
                  style: textTheme.titleMedium,
                ),
              ),
              SalesDirectionalIcon(
                Icons.chevron_right,
                color: tokens.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleItem {
  const _ModuleItem({
    required this.icon,
    required this.arabic,
    required this.english,
  });

  final IconData icon;
  final String arabic;
  final String english;
}
