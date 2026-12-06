import 'package:flutter/material.dart';

import '../../core/router/routes.dart';
import '../../core/theme/brand_palette.dart';
import '../../l10n/app_localizations.dart';

/// Bottom navigation bar with the four top level destinations.
///
/// Rendered by the router shell so each tab keeps its own navigation stack.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.currentTab,
    required this.onTabSelected,
    this.hasUnreadNotifications = false,
    super.key,
  });

  /// Tab currently displayed, derived from the active branch.
  final AppTab currentTab;

  /// Invoked with the tapped tab.
  final ValueChanged<AppTab> onTabSelected;
  final bool hasUnreadNotifications;

  /// Icons shown for each tab, in [AppTab] declaration order.
  static const Map<AppTab, ({IconData icon, IconData selectedIcon})> _icons =
      <AppTab, ({IconData icon, IconData selectedIcon})>{
        AppTab.home: (
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
        ),
        AppTab.rides: (
          icon: Icons.directions_car_outlined,
          selectedIcon: Icons.directions_car_rounded,
        ),
        AppTab.planning: (
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month_rounded,
        ),
        AppTab.profile: (
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget icon(AppTab tab, IconData data) => Icon(data);

    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: BrandPalette.green.withValues(alpha: 0.10),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? BrandPalette.green
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          return Theme.of(context).textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? BrandPalette.green
                : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          );
        }),
      ),
      child: NavigationBar(
        selectedIndex: currentTab.index,
        onDestinationSelected: (index) => onTabSelected(AppTab.values[index]),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: <Widget>[
          for (final tab in AppTab.values)
            NavigationDestination(
              icon: icon(tab, _icons[tab]!.icon),
              selectedIcon: icon(tab, _icons[tab]!.selectedIcon),
              label: _label(l10n, tab),
            ),
        ],
      ),
    );
  }

  static String _label(AppLocalizations l10n, AppTab tab) {
    return switch (tab) {
      AppTab.home => l10n.navHome,
      AppTab.rides => l10n.navRides,
      AppTab.planning => l10n.navPlanning,
      AppTab.profile => l10n.navProfile,
    };
  }
}
