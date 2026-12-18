import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../application/core/async_view_state.dart';
import '../../../application/features/features.dart';
import '../../../core/di/injection.dart';
import '../../../core/themes/design_tokens.dart';
import '../../../core/widgets/sales_widgets.dart';
import 'tabs/commercial_aging_tab.dart';
import 'tabs/fulfillment_backlog_tab.dart';
import 'tabs/sales_summary_tab.dart';

enum ReportsTab { summary, backlog, aging }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    this.initialTab = ReportsTab.summary,
    this.initialFrom,
    this.initialTo,
    this.initialPage = 1,
    this.initialPageSize = 50,
    this.reportsController,
  });

  final ReportsTab initialTab;
  final String? initialFrom;
  final String? initialTo;
  final int initialPage;
  final int initialPageSize;
  final ReportsController? reportsController;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ReportsTab _selectedTab;
  late final ReportsController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.index,
    );
    _tabController.addListener(_onTabChanged);
    _ownsController = widget.reportsController == null;
    _controller = widget.reportsController ?? sl<ReportsController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSelectedTab());
  }

  @override
  void didUpdateWidget(covariant ReportsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab &&
        _tabController.index != widget.initialTab.index) {
      _tabController.animateTo(widget.initialTab.index);
      _selectedTab = widget.initialTab;
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    if (_ownsController) _controller.close();
    super.dispose();
  }

  DateTime get _initialFrom =>
      DateTime.tryParse(widget.initialFrom ?? '') ??
      DateTime.now().subtract(const Duration(days: 30));

  DateTime get _initialTo =>
      DateTime.tryParse(widget.initialTo ?? '') ?? DateTime.now();

  void _loadSelectedTab() {
    if (!mounted) return;
    switch (_selectedTab) {
      case ReportsTab.summary:
        _controller.loadSalesSummary(from: _initialFrom, to: _initialTo);
        return;
      case ReportsTab.backlog:
        _controller.loadFulfillmentBacklog();
        return;
      case ReportsTab.aging:
        _controller.loadCommercialAging(
          page: widget.initialPage,
          pageSize: widget.initialPageSize,
        );
        return;
    }
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final tab = ReportsTab.values[_tabController.index];
    if (_selectedTab == tab) return;
    setState(() => _selectedTab = tab);
    _loadSelectedTab();
    final uri = Uri(path: '/reports', queryParameters: {'tab': tab.name});
    context.go(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SalesLayout.maxContentWidth,
          ),
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.medium),
                  child: LayoutBuilder(
                    builder: (context, headerConstraints) {
                      final heading = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic
                                ? 'التقارير والعمليات'
                                : 'Sales Operations & Aging Reports',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          SizedBox(height: tokens.spacing.extraSmall),
                          Text(
                            isArabic
                                ? 'متابعة المبيعات والتزامات التنفيذ والذمم'
                                : 'Monitor sales, fulfillment, and receivables',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      );
                      final actions = Wrap(
                        spacing: tokens.spacing.small,
                        runSpacing: tokens.spacing.small,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _loadSelectedTab,
                            icon: const Icon(Icons.refresh),
                            label: Text(isArabic ? 'تحديث يدوي' : 'Refresh'),
                          ),
                          TextButton(
                            onPressed: () => context.go('/products'),
                            child: Text(isArabic ? 'المنتجات' : 'Products'),
                          ),
                          TextButton(
                            onPressed: () => context.go('/orders'),
                            child: Text(isArabic ? 'الأوامر' : 'Orders'),
                          ),
                        ],
                      );

                      if (headerConstraints.maxWidth <
                          SalesLayout.compactBreakpoint) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            heading,
                            SizedBox(height: tokens.spacing.small),
                            actions,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: heading),
                          actions,
                        ],
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: tokens.spacing.medium,
                    end: tokens.spacing.medium,
                    bottom: tokens.spacing.small,
                  ),
                  child: SalesNoticeBanner(
                    tone: SalesStatusTone.info,
                    title: isArabic
                        ? 'تنبيه حداثة البيانات'
                        : 'Data freshness notice',
                    message: isArabic
                        ? 'قد يتأخر عرض الإسقاط غير المتزامن لبضع دقائق.'
                        : 'Asynchronous projection data may be a few minutes stale.',
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: tokens.spacing.medium,
                    end: tokens.spacing.medium,
                    bottom: tokens.spacing.small,
                  ),
                  child: BlocBuilder<ReportsController, AsyncViewState<Object>>(
                    bloc: _controller,
                    builder: (context, state) {
                      final timestamp = _controller.lastSuccessfulFetchAt;
                      final isArabic =
                          Localizations.localeOf(context).languageCode == 'ar';
                      final label = timestamp == null
                          ? (isArabic
                                ? 'لم ينجح أي جلب للتقارير بعد'
                                : 'No successful report fetch yet')
                          : _lastFetchLabel(context, timestamp, isArabic);
                      return Semantics(
                        liveRegion: true,
                        child: Text(
                          label,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: TabBar(
                  controller: _tabController,
                  tabs: [
                    Tab(text: isArabic ? 'ملخص المبيعات' : 'Sales summary'),
                    Tab(
                      text: isArabic
                          ? 'متأخرات التنفيذ'
                          : 'Fulfillment backlog',
                    ),
                    Tab(text: isArabic ? 'أعمار الديون' : 'Commercial aging'),
                  ],
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                SalesSummaryTab(
                  initialFrom: widget.initialFrom,
                  initialTo: widget.initialTo,
                  controller: _controller,
                ),
                FulfillmentBacklogTab(controller: _controller),
                CommercialAgingTab(
                  initialPage: widget.initialPage,
                  initialPageSize: widget.initialPageSize,
                  controller: _controller,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _lastFetchLabel(
    BuildContext context,
    DateTime timestamp,
    bool isArabic,
  ) {
    final localTimestamp = timestamp.toLocal();
    final materialLocalizations = MaterialLocalizations.of(context);
    final date = materialLocalizations.formatFullDate(localTimestamp);
    final time = materialLocalizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(localTimestamp),
    );
    final formattedTimestamp = '$date $time';
    return isArabic
        ? 'آخر جلب ناجح للتقارير: $formattedTimestamp'
        : 'Last successful report fetch: $formattedTimestamp';
  }
}
