import 'package:flutter/material.dart';

/// Icon that mirrors horizontally in RTL layouts.
///
/// Only directional icons belong here: back/forward arrows, sidebar collapse
/// chevrons, pagination next/prev and breadcrumbs. Non-directional icons
/// (checkmarks, warnings, locks, calendar, search) must keep their glyph.
///
/// Standard Material directional glyphs already set
/// [IconData.matchTextDirection], so Flutter mirrors them automatically. This
/// widget only adds a transform for custom directional glyphs that do not,
/// which prevents double-mirroring.
class SalesDirectionalIcon extends StatelessWidget {
  const SalesDirectionalIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// Key used by tests and diagnostics to identify the manual RTL mirror.
  static const mirrorKey = ValueKey('sales-directional-mirror');

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(
      icon,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );

    final shouldMirror =
        !icon.matchTextDirection &&
        Directionality.of(context) == TextDirection.rtl;
    if (!shouldMirror) return iconWidget;

    return Transform.flip(key: mirrorKey, flipX: true, child: iconWidget);
  }
}
