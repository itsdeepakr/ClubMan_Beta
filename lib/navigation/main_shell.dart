import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

/// Persistent navigation shell – bottom nav on mobile, rail on tablet/desktop.
class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _destinations = [
    _NavItem(icon: Icons.people_outline, label: 'Members', path: '/members'),
    _NavItem(icon: Icons.receipt_long_outlined, label: 'Fees', path: '/subscriptions'),
    _NavItem(icon: Icons.local_bar_outlined, label: 'Bar', path: '/liquor'),
    _NavItem(icon: Icons.person_add_outlined, label: 'Guests', path: '/guests'),
    _NavItem(icon: Icons.pool_outlined, label: 'Amenities', path: '/amenities'),
    _NavItem(icon: Icons.bar_chart_outlined, label: 'Reports', path: '/reports'),
  ];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (var i = 0; i < _destinations.length; i++) {
      if (location.startsWith(_destinations[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = ResponsiveBreakpoints.of(context).largerThan(MOBILE);
    final selectedIndex = _selectedIndex(context);

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              extended: ResponsiveBreakpoints.of(context).largerThan(TABLET),
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
              onDestinationSelected: (i) =>
                  context.go(_destinations[i].path),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: _ClubmanLogo(compact: !ResponsiveBreakpoints.of(context).largerThan(TABLET)),
              ),
              backgroundColor: AppColors.cardSurface,
              indicatorColor: AppColors.primaryRedLight,
              selectedIconTheme:
                  const IconThemeData(color: AppColors.primaryRed),
              unselectedIconTheme:
                  const IconThemeData(color: AppColors.textSecondary),
              selectedLabelTextStyle: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.primaryRed, fontWeight: FontWeight.w600),
              unselectedLabelTextStyle:
                  AppTextStyles.labelMedium,
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.border,
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => context.go(_destinations[i].path),
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String path;
  const _NavItem({required this.icon, required this.label, required this.path});
}

class _ClubmanLogo extends StatelessWidget {
  final bool compact;
  const _ClubmanLogo({this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: AppColors.primaryRed,
          child: Text('C',
              style: TextStyle(
                color: AppColors.cardSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              )),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.primaryRed,
            radius: 18,
            child: Text('C',
                style: TextStyle(
                  color: AppColors.cardSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                )),
          ),
          const SizedBox(width: 10),
          Text('Clubman',
              style: AppTextStyles.headlineSmall
                  .copyWith(color: AppColors.primaryRed)),
        ],
      ),
    );
  }
}
