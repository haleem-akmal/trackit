import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../themes/app_colors.dart';

/// Shell screen with bottom navigation bar
class ShellScreen extends StatelessWidget {
  final Widget child;

  const ShellScreen({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/habits')) return 1;
    if (location.startsWith('/expenses')) return 2;
    if (location.startsWith('/todo')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
      case 1:
        context.go('/habits');
      case 2:
        context.go('/expenses');
      case 3:
        context.go('/todo');
      case 4:
        context.go('/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _onItemTapped(context, index),
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Iconsax.home),
            selectedIcon: Icon(Iconsax.home_15, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.repeat),
            selectedIcon: Icon(Iconsax.repeat5, color: AppColors.primary),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.wallet_3),
            selectedIcon: Icon(Iconsax.wallet_15, color: AppColors.primary),
            label: 'Expenses',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.task_square),
            selectedIcon: Icon(Iconsax.task_square5, color: AppColors.primary),
            label: 'To-Do',
          ),
          NavigationDestination(
            icon: Icon(Iconsax.setting_2),
            selectedIcon: Icon(Iconsax.setting_25, color: AppColors.primary),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
