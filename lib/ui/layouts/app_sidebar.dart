import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/themes/design_tokens.dart';
import 'navigation_items.dart' as nav;

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.locale,
    required this.roles,
    this.isRail = false,
  });

  final Locale locale;
  final Set<String> roles;
  final bool isRail;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    final location = GoRouterState.of(context).uri.path;
    final isArabic = locale.languageCode == 'ar';

    final groups = nav.NavigationItems.groups.where((group) {
      return nav.NavigationItems.isVisible(group.permissions, roles);
    }).toList();

    return Container(
      width: isRail
          ? SalesLayout.sidebarRailWidth
          : SalesLayout.sidebarExpandedWidth,
      decoration: BoxDecoration(
        color: tokens.colors.bgSurface,
        border: BorderDirectional(
          end: BorderSide(color: tokens.colors.borderDefault),
        ),
      ),
      child: SafeArea(
        child: isRail
            ? ListView(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.small),
                children: [
                  for (final group in groups)
                    for (final destination in group.destinations)
                      if (nav.NavigationItems.isVisible(
                        destination.permissions,
                        roles,
                      ))
                        _RailItem(
                          destination: destination,
                          active:
                              location == destination.route ||
                              location.startsWith('${destination.route}/'),
                          tooltip: destination.labelFor(locale),
                        ),
                ],
              )
            : ListView(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.small),
                children: [
                  for (final group in groups) ...[
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: tokens.spacing.medium,
                        end: tokens.spacing.small,
                        top: tokens.spacing.small,
                        bottom: tokens.spacing.extraSmall,
                      ),
                      child: Text(
                        group.labelFor(locale),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: tokens.colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (final destination in group.destinations)
                      if (nav.NavigationItems.isVisible(
                        destination.permissions,
                        roles,
                      ))
                        _ExpandedItem(
                          destination: destination,
                          active:
                              location == destination.route ||
                              location.startsWith('${destination.route}/'),
                          isArabic: isArabic,
                        ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ExpandedItem extends StatelessWidget {
  const _ExpandedItem({
    required this.destination,
    required this.active,
    required this.isArabic,
  });

  final nav.NavigationDestination destination;
  final bool active;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: tokens.spacing.small,
        end: tokens.spacing.small,
        bottom: tokens.spacing.extraSmall,
      ),
      child: Material(
        color: active ? tokens.colors.infoBg : Colors.transparent,
        borderRadius: tokens.radii.controlRadius,
        child: InkWell(
          borderRadius: tokens.radii.controlRadius,
          onTap: () {
            context.go(destination.route);
            if (Scaffold.of(context).hasDrawer &&
                Scaffold.of(context).isDrawerOpen) {
              Navigator.of(context).pop();
            }
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spacing.smallMedium,
              vertical: tokens.spacing.small,
            ),
            child: Row(
              children: [
                Icon(
                  destination.icon,
                  size: 20,
                  color: active
                      ? tokens.colors.infoFg
                      : tokens.colors.textSecondary,
                ),
                SizedBox(width: tokens.spacing.small),
                Expanded(
                  child: Text(
                    destination.labelFor(
                      isArabic ? const Locale('ar') : const Locale('en'),
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: active
                          ? tokens.colors.infoFg
                          : tokens.colors.textPrimary,
                      fontWeight: active ? FontWeight.w600 : null,
                    ),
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

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.destination,
    required this.active,
    required this.tooltip,
  });

  final nav.NavigationDestination destination;
  final bool active;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final tokens = SalesThemeTokens.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.extraSmall),
      child: Tooltip(
        message: tooltip,
        child: IconButton(
          onPressed: () => context.go(destination.route),
          style: IconButton.styleFrom(
            backgroundColor: active ? tokens.colors.infoBg : Colors.transparent,
            foregroundColor: active
                ? tokens.colors.infoFg
                : tokens.colors.textSecondary,
            shape: RoundedRectangleBorder(
              borderRadius: tokens.radii.controlRadius,
            ),
          ),
          icon: Icon(destination.icon),
        ),
      ),
    );
  }
}
