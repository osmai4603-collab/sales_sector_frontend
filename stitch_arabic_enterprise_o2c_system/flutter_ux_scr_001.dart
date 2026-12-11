import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================================
// 1. DESIGN SYSTEM TOKENS (WCAG 2.2 AA — Light & Dark Modes)
//    Note: Per DESIGN.md, this system uses flat neutral surfaces and 1px
//    borders with zero decorative gradients and no backdrop blur.
// ============================================================================

class SessionPalette {
  final Color canvas;
  final Color surface;
  final Color onSurface;
  final Color onSurfaceSecondary;
  final Color subtle;
  final Color borderDefault;
  final Color borderControl;
  final Color primary;
  final Color onPrimary;
  final Color focusRing;
  final Color info;
  final Color onInfo;
  final Color warning;
  final Color onWarning;
  final Color danger;
  final Color onDanger;
  final Color backdrop;

  const SessionPalette({
    required this.canvas,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceSecondary,
    required this.subtle,
    required this.borderDefault,
    required this.borderControl,
    required this.primary,
    required this.onPrimary,
    required this.focusRing,
    required this.info,
    required this.onInfo,
    required this.warning,
    required this.onWarning,
    required this.danger,
    required this.onDanger,
    required this.backdrop,
  });

  static const SessionPalette light = SessionPalette(
    canvas: Color(0xFFF6F8FA),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1F2328),
    onSurfaceSecondary: Color(0xFF57606A),
    subtle: Color(0xFFEEF2F6),
    borderDefault: Color(0xFFD0D7DE),
    borderControl: Color(0xFF858E98),
    primary: Color(0xFF0969DA),
    onPrimary: Color(0xFFFFFFFF),
    focusRing: Color(0xFF0550AE),
    info: Color(0xFFDDF4FF),
    onInfo: Color(0xFF0550AE),
    warning: Color(0xFFFFF8C5),
    onWarning: Color(0xFF7D4E00),
    danger: Color(0xFFFFEBE9),
    onDanger: Color(0xFFA40E26),
    backdrop: Color(0x661F2328), // onSurface @ 40%
  );

  static const SessionPalette dark = SessionPalette(
    canvas: Color(0xFF0D1117),
    surface: Color(0xFF161B22),
    onSurface: Color(0xFFF0F6FC),
    onSurfaceSecondary: Color(0xFF9198A1),
    subtle: Color(0xFF1F2630),
    borderDefault: Color(0xFF30363D),
    borderControl: Color(0xFF6E7681),
    primary: Color(0xFF4493F8),
    onPrimary: Color(0xFF0D1117),
    focusRing: Color(0xFF79C0FF),
    info: Color(0xFF12263A),
    onInfo: Color(0xFF79C0FF),
    warning: Color(0xFF2D2206),
    onWarning: Color(0xFFD29922),
    danger: Color(0xFF331418),
    onDanger: Color(0xFFFF7B72),
    backdrop: Color(0xBF0D1117), // canvas @ 75%
  );
}

class SessionSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class SessionRadii {
  static const double control = 6;
  static const double card = 6;
  static const double pill = 9999;
}

class SessionTypography {
  static const String sansFont = 'IBM Plex Sans Arabic';
  static const String monoFont = 'IBM Plex Mono';

  static TextStyle display(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.35,
    color: color,
  );

  static TextStyle heading(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: color,
  );

  static TextStyle body(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: color,
  );

  static TextStyle label(Color color) => TextStyle(
    fontFamily: sansFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
  );

  static TextStyle caption(Color color, {bool numeric = false}) => TextStyle(
    fontFamily: numeric ? monoFont : sansFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: color,
    fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
  );

  static TextStyle numeric(Color color, {bool underline = false}) => TextStyle(
    fontFamily: monoFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: color,
    decoration: underline ? TextDecoration.underline : null,
    decorationColor: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

// ============================================================================
// 2. DATA MODELS (Injected into UI)
// ============================================================================

enum SessionLanguage { ar, en }

class SessionScopeModel {
  final String tenantId;
  final String companyId;
  final String userNameAr;
  final String userNameEn;
  final String userInitial;

  const SessionScopeModel({
    required this.tenantId,
    required this.companyId,
    required this.userNameAr,
    required this.userNameEn,
    required this.userInitial,
  });
}

class SessionNavItemModel {
  final String id;
  final String labelAr;
  final String labelEn;
  final IconData icon;

  const SessionNavItemModel({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
  });
}

class ErrorAlertBannerModel {
  final int httpStatus;
  final String messageAr;
  final String messageEn;
  final String correlationId;

  const ErrorAlertBannerModel({
    required this.httpStatus,
    required this.messageAr,
    required this.messageEn,
    required this.correlationId,
  });
}

class SessionExpiredDialogModel {
  final String titleAr;
  final String titleEn;
  final String descriptionAr;
  final String descriptionEn;
  final String actionLabelAr;
  final String actionLabelEn;

  const SessionExpiredDialogModel({
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.actionLabelAr,
    required this.actionLabelEn,
  });
}

class SessionErrorStatesData {
  final SessionScopeModel scope;
  final List<SessionNavItemModel> navItems;
  final String backgroundPageTitleAr;
  final String backgroundPageTitleEn;
  final ErrorAlertBannerModel errorBanner;
  final SessionExpiredDialogModel sessionDialog;

  const SessionErrorStatesData({
    required this.scope,
    required this.navItems,
    required this.backgroundPageTitleAr,
    required this.backgroundPageTitleEn,
    required this.errorBanner,
    required this.sessionDialog,
  });

  factory SessionErrorStatesData.sample() {
    return const SessionErrorStatesData(
      scope: SessionScopeModel(
        tenantId: 'tenant-01',
        companyId: 'comp-ye-01',
        userNameAr: 'مدير المبيعات',
        userNameEn: 'Sales Manager',
        userInitial: 'م',
      ),
      navItems: [
        SessionNavItemModel(
          id: 'reports',
          labelAr: 'التقارير والعمليات',
          labelEn: 'Reports & Operations',
          icon: Icons.bar_chart_outlined,
        ),
        SessionNavItemModel(
          id: 'catalog',
          labelAr: 'كتالوج المنتجات',
          labelEn: 'Product Catalog',
          icon: Icons.inventory_2_outlined,
        ),
        SessionNavItemModel(
          id: 'pricing',
          labelAr: 'محاكي التسعير',
          labelEn: 'Pricing Simulator',
          icon: Icons.calculate_outlined,
        ),
      ],
      backgroundPageTitleAr: 'تقارير العمليات وأعمار الديون',
      backgroundPageTitleEn: 'Operations & Commercial Aging Reports',
      errorBanner: ErrorAlertBannerModel(
        httpStatus: 403,
        messageAr: 'ليس لديك صلاحية لتنفيذ هذا الإجراء. رمز التتبع:',
        messageEn:
            'You do not have permission to perform this action. Trace ID:',
        correlationId: 'corr-9f8a7b6c-1234',
      ),
      sessionDialog: SessionExpiredDialogModel(
        titleAr: 'انتهت صلاحية الجلسة',
        titleEn: 'Session Expired',
        descriptionAr:
            'انتهت صلاحية الجلسة. تم حفظ بياناتك مؤقتًا؛ يُرجى إعادة المصادقة للمتابعة.',
        descriptionEn:
            'Your session has expired. Your work has been temporarily saved; please re-authenticate to continue.',
        actionLabelAr: 'إعادة المصادقة',
        actionLabelEn: 'Re-authenticate',
      ),
    );
  }
}

// ============================================================================
// 3. MAIN STATEFUL SCREEN
// ============================================================================

class SessionErrorStatesScreen extends StatefulWidget {
  final SessionErrorStatesData data;
  final VoidCallback? onReauthenticate;
  final ValueChanged<String>? onNavigate;

  const SessionErrorStatesScreen({
    super.key,
    required this.data,
    this.onReauthenticate,
    this.onNavigate,
  });

  @override
  State<SessionErrorStatesScreen> createState() =>
      _SessionErrorStatesScreenState();
}

class _SessionErrorStatesScreenState extends State<SessionErrorStatesScreen> {
  bool _isDarkMode = false;
  SessionLanguage _language = SessionLanguage.ar;
  bool _isSidebarOpen = true;
  String _activeNavId = 'reports';
  bool _isBannerVisible = true;
  bool _isCorrelationCopied = false;
  bool _isSessionModalVisible = true;
  bool _isReauthenticating = false;
  Timer? _copyResetTimer;

  @override
  void dispose() {
    _copyResetTimer?.cancel();
    super.dispose();
  }

  SessionPalette get _palette =>
      _isDarkMode ? SessionPalette.dark : SessionPalette.light;

  bool get _isAr => _language == SessionLanguage.ar;

  Future<void> _copyCorrelationId() async {
    await Clipboard.setData(
      ClipboardData(text: widget.data.errorBanner.correlationId),
    );
    if (!mounted) return;
    setState(() => _isCorrelationCopied = true);
    _copyResetTimer?.cancel();
    _copyResetTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _isCorrelationCopied = false);
      }
    });
  }

  Future<void> _handleReauthenticate() async {
    if (_isReauthenticating) return;
    setState(() => _isReauthenticating = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _isReauthenticating = false;
      _isSessionModalVisible = false;
    });
    widget.onReauthenticate?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = _palette;

    return Directionality(
      textDirection: _isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: palette.canvas,
        body: Column(
          children: [
            SessionTopUtilityBar(
              palette: palette,
              isAr: _isAr,
              isDarkMode: _isDarkMode,
              scope: widget.data.scope,
              onToggleSidebar: () {
                setState(() => _isSidebarOpen = !_isSidebarOpen);
              },
              onSelectLanguage: (lang) {
                setState(() => _language = lang);
              },
              onToggleTheme: () {
                setState(() => _isDarkMode = !_isDarkMode);
              },
            ),
            if (_isBannerVisible)
              GlobalErrorAlertBanner(
                palette: palette,
                isAr: _isAr,
                banner: widget.data.errorBanner,
                isCopied: _isCorrelationCopied,
                onCopyCorrelation: _copyCorrelationId,
                onDismiss: () {
                  setState(() => _isBannerVisible = false);
                },
              ),
            Expanded(
              child: Stack(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isDesktop = constraints.maxWidth >= 1024;
                      final showSidebar = isDesktop && _isSidebarOpen;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showSidebar)
                            SessionNavigationSidebar(
                              palette: palette,
                              isAr: _isAr,
                              items: widget.data.navItems,
                              activeNavId: _activeNavId,
                              onSelectNav: (id) {
                                setState(() => _activeNavId = id);
                                widget.onNavigate?.call(id);
                              },
                            ),
                          Expanded(
                            child: UnderlyingCanvasSkeleton(
                              palette: palette,
                              title: _isAr
                                  ? widget.data.backgroundPageTitleAr
                                  : widget.data.backgroundPageTitleEn,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (_isSessionModalVisible)
                    SessionExpiredModalOverlay(
                      palette: palette,
                      isAr: _isAr,
                      dialog: widget.data.sessionDialog,
                      isLoading: _isReauthenticating,
                      onReauthenticate: _handleReauthenticate,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 4. REUSABLE WIDGETS (With Stateful Hover, Focus, Pressed & Variant Styles)
// ============================================================================

class SessionTopUtilityBar extends StatelessWidget {
  final SessionPalette palette;
  final bool isAr;
  final bool isDarkMode;
  final SessionScopeModel scope;
  final VoidCallback onToggleSidebar;
  final ValueChanged<SessionLanguage> onSelectLanguage;
  final VoidCallback onToggleTheme;

  const SessionTopUtilityBar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.isDarkMode,
    required this.scope,
    required this.onToggleSidebar,
    required this.onSelectLanguage,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: SessionSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
          bottom: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Row(
        children: [
          _UtilityIconButton(
            palette: palette,
            icon: Icons.menu,
            tooltip: isAr ? 'طي أو توسيع القائمة الجانبية' : 'Toggle Sidebar',
            onPressed: onToggleSidebar,
          ),
          const SizedBox(width: SessionSpacing.md),
          Flexible(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isAr
                        ? 'نظام المبيعات والتدفق النقدي'
                        : 'Sales & Cashflow System',
                    style: SessionTypography.heading(palette.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: SessionSpacing.md),
                _ScopePillBadge(palette: palette, isAr: isAr, scope: scope),
              ],
            ),
          ),
          const SizedBox(width: SessionSpacing.md),
          _LanguageSwitcherPill(
            palette: palette,
            isAr: isAr,
            onSelectLanguage: onSelectLanguage,
          ),
          const SizedBox(width: SessionSpacing.md),
          _UtilityIconButton(
            palette: palette,
            icon: isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: isAr ? 'تبديل المظهر الفاتح والداكن' : 'Toggle Theme',
            onPressed: onToggleTheme,
          ),
          const SizedBox(width: SessionSpacing.md),
          _UserAvatarChip(palette: palette, isAr: isAr, scope: scope),
        ],
      ),
    );
  }
}

class _UtilityIconButton extends StatefulWidget {
  final SessionPalette palette;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _UtilityIconButton({
    required this.palette,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_UtilityIconButton> createState() => _UtilityIconButtonState();
}

class _UtilityIconButtonState extends State<_UtilityIconButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Tooltip(
      message: widget.tooltip,
      child: FocusableActionDetector(
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        mouseCursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _hovered ? p.subtle : p.surface,
              borderRadius: BorderRadius.circular(SessionRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : p.borderControl,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Icon(widget.icon, size: 18, color: p.onSurface),
          ),
        ),
      ),
    );
  }
}

class _ScopePillBadge extends StatelessWidget {
  final SessionPalette palette;
  final bool isAr;
  final SessionScopeModel scope;

  const _ScopePillBadge({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SessionSpacing.md,
        vertical: SessionSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(SessionRadii.pill),
        border: Border.all(color: palette.borderDefault, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.domain_outlined,
            size: 15,
            color: palette.onSurfaceSecondary,
          ),
          const SizedBox(width: SessionSpacing.xs),
          Text(
            isAr ? 'المستأجر: ' : 'Tenant: ',
            style: SessionTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.tenantId,
              style: SessionTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
          Text(
            isAr ? ' · الشركة: ' : ' · Company: ',
            style: SessionTypography.caption(palette.onSurfaceSecondary),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              scope.companyId,
              style: SessionTypography.caption(
                palette.onSurface,
                numeric: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSwitcherPill extends StatelessWidget {
  final SessionPalette palette;
  final bool isAr;
  final ValueChanged<SessionLanguage> onSelectLanguage;

  const _LanguageSwitcherPill({
    required this.palette,
    required this.isAr,
    required this.onSelectLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SessionSpacing.xs),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(SessionRadii.pill),
        border: Border.all(color: palette.borderControl, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguagePillOption(
            palette: palette,
            label: 'العربية',
            isSelected: isAr,
            onTap: () => onSelectLanguage(SessionLanguage.ar),
          ),
          _LanguagePillOption(
            palette: palette,
            label: 'English',
            isSelected: !isAr,
            onTap: () => onSelectLanguage(SessionLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LanguagePillOption extends StatefulWidget {
  final SessionPalette palette;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguagePillOption({
    required this.palette,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_LanguagePillOption> createState() => _LanguagePillOptionState();
}

class _LanguagePillOptionState extends State<_LanguagePillOption> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
            horizontal: SessionSpacing.md,
            vertical: SessionSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected ? p.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(SessionRadii.pill),
            border: widget.isSelected
                ? Border.all(color: p.borderDefault, width: 1)
                : Border.all(color: Colors.transparent, width: 1),
          ),
          child: Text(
            widget.label,
            style: SessionTypography.label(
              widget.isSelected || _hovered
                  ? p.onSurface
                  : p.onSurfaceSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _UserAvatarChip extends StatefulWidget {
  final SessionPalette palette;
  final bool isAr;
  final SessionScopeModel scope;

  const _UserAvatarChip({
    required this.palette,
    required this.isAr,
    required this.scope,
  });

  @override
  State<_UserAvatarChip> createState() => _UserAvatarChipState();
}

class _UserAvatarChipState extends State<_UserAvatarChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: SessionSpacing.sm),
        decoration: BoxDecoration(
          color: _hovered ? p.subtle : p.surface,
          borderRadius: BorderRadius.circular(SessionRadii.control),
          border: Border.all(color: p.borderControl, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.info,
                borderRadius: BorderRadius.circular(SessionRadii.pill),
              ),
              child: Text(
                widget.scope.userInitial,
                style: SessionTypography.caption(p.onInfo),
              ),
            ),
            const SizedBox(width: SessionSpacing.sm),
            Text(
              widget.isAr ? widget.scope.userNameAr : widget.scope.userNameEn,
              style: SessionTypography.label(p.onSurface),
            ),
            const SizedBox(width: SessionSpacing.xs),
            Icon(Icons.expand_more, size: 16, color: p.onSurfaceSecondary),
          ],
        ),
      ),
    );
  }
}

class GlobalErrorAlertBanner extends StatelessWidget {
  final SessionPalette palette;
  final bool isAr;
  final ErrorAlertBannerModel banner;
  final bool isCopied;
  final VoidCallback onCopyCorrelation;
  final VoidCallback onDismiss;

  const GlobalErrorAlertBanner({
    super.key,
    required this.palette,
    required this.isAr,
    required this.banner,
    required this.isCopied,
    required this.onCopyCorrelation,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: SessionSpacing.xl,
        vertical: SessionSpacing.md,
      ),
      decoration: BoxDecoration(
        color: palette.danger,
        border: Border(
          bottom: BorderSide(
            color: palette.onDanger.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: SessionSpacing.md,
        runSpacing: SessionSpacing.sm,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 20, color: palette.onDanger),
              const SizedBox(width: SessionSpacing.md),
              Flexible(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: SessionSpacing.xs,
                  children: [
                    Text(
                      isAr ? banner.messageAr : banner.messageEn,
                      style: SessionTypography.body(palette.onDanger),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: SelectableText(
                        banner.correlationId,
                        style: SessionTypography.numeric(
                          palette.onDanger,
                          underline: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CopyCorrelationButton(
                palette: palette,
                isAr: isAr,
                isCopied: isCopied,
                onPressed: onCopyCorrelation,
              ),
              const SizedBox(width: SessionSpacing.sm),
              _DismissBannerButton(
                palette: palette,
                tooltip: isAr ? 'إغلاق التنبيه' : 'Dismiss alert',
                onPressed: onDismiss,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CopyCorrelationButton extends StatefulWidget {
  final SessionPalette palette;
  final bool isAr;
  final bool isCopied;
  final VoidCallback onPressed;

  const _CopyCorrelationButton({
    required this.palette,
    required this.isAr,
    required this.isCopied,
    required this.onPressed,
  });

  @override
  State<_CopyCorrelationButton> createState() => _CopyCorrelationButtonState();
}

class _CopyCorrelationButtonState extends State<_CopyCorrelationButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(
            horizontal: SessionSpacing.md,
            vertical: SessionSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: _hovered ? p.subtle : p.surface,
            borderRadius: BorderRadius.circular(SessionRadii.control),
            border: Border.all(
              color: _focused ? p.focusRing : p.onDanger.withValues(alpha: 0.4),
              width: _focused ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.isCopied ? Icons.check : Icons.content_copy_outlined,
                size: 16,
                color: p.onDanger,
              ),
              const SizedBox(width: SessionSpacing.xs),
              Text(
                widget.isCopied
                    ? (widget.isAr ? 'تم النسخ' : 'Copied')
                    : (widget.isAr ? 'نسخ رمز التتبع' : 'Copy Trace ID'),
                style: SessionTypography.label(p.onDanger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DismissBannerButton extends StatefulWidget {
  final SessionPalette palette;
  final String tooltip;
  final VoidCallback onPressed;

  const _DismissBannerButton({
    required this.palette,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_DismissBannerButton> createState() => _DismissBannerButtonState();
}

class _DismissBannerButtonState extends State<_DismissBannerButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Tooltip(
      message: widget.tooltip,
      child: FocusableActionDetector(
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        mouseCursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _hovered
                  ? p.surface.withValues(alpha: 0.5)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(SessionRadii.control),
              border: _focused
                  ? Border.all(color: p.focusRing, width: 2)
                  : null,
            ),
            child: Icon(Icons.close, size: 18, color: p.onDanger),
          ),
        ),
      ),
    );
  }
}

class SessionNavigationSidebar extends StatelessWidget {
  final SessionPalette palette;
  final bool isAr;
  final List<SessionNavItemModel> items;
  final String activeNavId;
  final ValueChanged<String> onSelectNav;

  const SessionNavigationSidebar({
    super.key,
    required this.palette,
    required this.isAr,
    required this.items,
    required this.activeNavId,
    required this.onSelectNav,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(SessionSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        border: BorderDirectional(
          end: BorderSide(color: palette.borderDefault, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SessionSpacing.md,
              vertical: SessionSpacing.xs,
            ),
            child: Text(
              isAr ? 'النطاق التشغيلي الجاهز' : 'Ready Operational Scope',
              style: SessionTypography.caption(palette.onSurfaceSecondary),
            ),
          ),
          const SizedBox(height: SessionSpacing.xs),
          for (final item in items) ...[
            _SidebarNavTile(
              palette: palette,
              isAr: isAr,
              item: item,
              isActive: item.id == activeNavId,
              onTap: () => onSelectNav(item.id),
            ),
            const SizedBox(height: SessionSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  final SessionPalette palette;
  final bool isAr;
  final SessionNavItemModel item;
  final bool isActive;
  final VoidCallback onTap;

  const _SidebarNavTile({
    required this.palette,
    required this.isAr,
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    Color bgColor = Colors.transparent;
    Color textColor = p.onSurface;
    Color iconColor = p.onSurfaceSecondary;
    Border? border;

    if (widget.isActive) {
      bgColor = p.info;
      textColor = p.onInfo;
      iconColor = p.onInfo;
      border = Border.all(color: p.onInfo.withValues(alpha: 0.2), width: 1);
    } else if (_hovered) {
      bgColor = p.subtle;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: SessionSpacing.md,
            vertical: SessionSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(SessionRadii.control),
            border: border,
          ),
          child: Row(
            children: [
              Icon(widget.item.icon, size: 18, color: iconColor),
              const SizedBox(width: SessionSpacing.md),
              Expanded(
                child: Text(
                  widget.isAr ? widget.item.labelAr : widget.item.labelEn,
                  style: SessionTypography.label(textColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UnderlyingCanvasSkeleton extends StatelessWidget {
  final SessionPalette palette;
  final String title;

  const UnderlyingCanvasSkeleton({
    super.key,
    required this.palette,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SessionSpacing.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: SessionTypography.display(palette.onSurface)),
              const SizedBox(height: SessionSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 4
                      : (constraints.maxWidth >= 560 ? 2 : 1);
                  const gap = SessionSpacing.lg;
                  final cardWidth =
                      (constraints.maxWidth - (cols - 1) * gap) / cols;

                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: List.generate(
                      4,
                      (_) => Container(
                        width: cardWidth,
                        height: 96,
                        padding: const EdgeInsets.all(SessionSpacing.lg),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(
                            SessionRadii.card,
                          ),
                          border: Border.all(
                            color: palette.borderDefault,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: SessionSpacing.lg),
              Container(
                height: 320,
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(SessionRadii.card),
                  border: Border.all(color: palette.borderDefault, width: 1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SessionExpiredModalOverlay extends StatelessWidget {
  final SessionPalette palette;
  final bool isAr;
  final SessionExpiredDialogModel dialog;
  final bool isLoading;
  final VoidCallback onReauthenticate;

  const SessionExpiredModalOverlay({
    super.key,
    required this.palette,
    required this.isAr,
    required this.dialog,
    required this.isLoading,
    required this.onReauthenticate,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: palette.backdrop,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(SessionSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(SessionSpacing.xl),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(SessionRadii.card),
              border: Border.all(color: palette.borderDefault, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.warning,
                        borderRadius: BorderRadius.circular(SessionRadii.card),
                      ),
                      child: Icon(
                        Icons.lock_outline,
                        size: 22,
                        color: palette.onWarning,
                      ),
                    ),
                    const SizedBox(width: SessionSpacing.md),
                    Expanded(
                      child: Text(
                        isAr ? dialog.titleAr : dialog.titleEn,
                        style: SessionTypography.heading(palette.onSurface),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SessionSpacing.lg),
                Text(
                  isAr ? dialog.descriptionAr : dialog.descriptionEn,
                  style: SessionTypography.body(palette.onSurfaceSecondary),
                ),
                const SizedBox(height: SessionSpacing.xl),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _ReauthPrimaryButton(
                    palette: palette,
                    label: isAr ? dialog.actionLabelAr : dialog.actionLabelEn,
                    isLoading: isLoading,
                    onPressed: onReauthenticate,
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

class _ReauthPrimaryButton extends StatefulWidget {
  final SessionPalette palette;
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const _ReauthPrimaryButton({
    required this.palette,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_ReauthPrimaryButton> createState() => _ReauthPrimaryButtonState();
}

class _ReauthPrimaryButtonState extends State<_ReauthPrimaryButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    double opacity = 1.0;
    if (widget.isLoading) {
      opacity = 0.75;
    } else if (_pressed) {
      opacity = 0.85;
    } else if (_hovered) {
      opacity = 0.90;
    }

    return FocusableActionDetector(
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      mouseCursor: widget.isLoading
          ? SystemMouseCursors.progress
          : SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: widget.isLoading
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: widget.isLoading
            ? null
            : (_) => setState(() => _pressed = false),
        onTapCancel: widget.isLoading
            ? null
            : () => setState(() => _pressed = false),
        onTap: widget.isLoading ? null : widget.onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: opacity,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(
              horizontal: SessionSpacing.xl,
              vertical: SessionSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: p.primary,
              borderRadius: BorderRadius.circular(SessionRadii.control),
              border: Border.all(
                color: _focused ? p.focusRing : p.primary,
                width: _focused ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.isLoading)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(p.onPrimary),
                    ),
                  )
                else
                  Icon(Icons.login, size: 18, color: p.onPrimary),
                const SizedBox(width: SessionSpacing.sm),
                Text(widget.label, style: SessionTypography.label(p.onPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
