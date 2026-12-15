import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/l10n_extensions.dart';

enum NavTab {
  home(AppRoutes.dashboard),
  history(AppRoutes.history),
  report(AppRoutes.report),
  profile(AppRoutes.profile);

  final String route;

  const NavTab(this.route);
}

/// Bottom bar: Home, History, Report and Profile.
class AppBottomNavBar extends StatelessWidget {
  final NavTab current;
  final ValueChanged<NavTab> onTabSelected;

  const AppBottomNavBar({super.key, required this.current, required this.onTabSelected});

  /// Default tab switching: Home pops back to the dashboard; other tabs sit
  /// on top of it (one at a time, so the stack never grows).
  static void navigate(BuildContext context, NavTab from, NavTab to) {
    if (from == to) return;
    final nav = Navigator.of(context);
    if (to == NavTab.home) {
      nav.popUntil(ModalRoute.withName(AppRoutes.dashboard));
    } else if (from == NavTab.home) {
      nav.pushNamed(to.route);
    } else {
      nav.pushReplacementNamed(to.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      height: 74 + bottomInset,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          _item(NavTab.home, Icons.home_outlined, Icons.home_rounded, l10n.navHome),
          _item(NavTab.history, Icons.history_rounded, Icons.history_rounded, l10n.navHistory),
          _item(
            NavTab.report,
            Icons.description_outlined,
            Icons.description_rounded,
            l10n.navReport,
          ),
          _item(
            NavTab.profile,
            Icons.person_outline_rounded,
            Icons.person_rounded,
            l10n.navProfile,
          ),
        ],
      ),
    );
  }

  Widget _item(NavTab tab, IconData icon, IconData activeIcon, String label) {
    return Expanded(
      child: _NavItem(
        icon: icon,
        activeIcon: activeIcon,
        label: label,
        active: current == tab,
        onTap: () => onTabSelected(tab),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.textPrimary : AppColors.textHint;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(active ? activeIcon : icon, size: 24, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
