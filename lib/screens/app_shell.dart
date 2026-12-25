import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:harvestlist/nav.dart';
import 'package:harvestlist/theme.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  int _indexForLocation(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith(AppRoutes.mealPlanner)) return 1;
    if (location.startsWith(AppRoutes.groceries)) return 2;
    if (location.startsWith(AppRoutes.savings)) return 3;
    if (location.startsWith(AppRoutes.favorites)) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: cs.surface,
            boxShadow: [BoxShadow(color: cs.shadow.withValues(alpha: 0.12), blurRadius: 18, offset: const Offset(0, -6))],
            border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.35))),
          ),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: cs.surface,
              indicatorColor: Colors.transparent,
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final isSelected = states.contains(WidgetState.selected);
                return TextStyle(
                  color: isSelected ? cs.primary : cs.onSurface.withValues(alpha: 0.70),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  fontSize: 12,
                );
              }),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                final isSelected = states.contains(WidgetState.selected);
                return IconThemeData(
                  color: isSelected ? cs.primary : cs.onSurface.withValues(alpha: 0.70),
                  size: isSelected ? 26 : 24,
                );
              }),
            ),
            child: NavigationBar(
              height: 66,
              backgroundColor: cs.surface,
              indicatorColor: Colors.transparent,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              selectedIndex: _indexForLocation(context),
              onDestinationSelected: (i) => _onTap(context, i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Meal Plan'),
                NavigationDestination(icon: Icon(Icons.shopping_basket_outlined), selectedIcon: Icon(Icons.shopping_basket), label: 'Groceries'),
                NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'Savings'),
                NavigationDestination(icon: Icon(Icons.favorite_border_rounded), selectedIcon: Icon(Icons.favorite_rounded), label: 'Favorites'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
