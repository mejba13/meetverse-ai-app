import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../widgets/offline_banner.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';

class ShellScaffold extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const ShellScaffold({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.5),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          backgroundColor: AppColors.obsidian,
          indicatorColor: AppColors.lime.withValues(alpha: 0.15),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: AppColors.lime),
              label: 'Dashboard',
            ),
            const NavigationDestination(
              icon: Icon(Icons.check_circle_outline),
              selectedIcon: Icon(Icons.check_circle, color: AppColors.lime),
              label: 'Actions',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: (unreadCount.valueOrNull ?? 0) > 0,
                label: Text('${unreadCount.valueOrNull ?? 0}'),
                backgroundColor: AppColors.error,
                child: const Icon(Icons.notifications_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: (unreadCount.valueOrNull ?? 0) > 0,
                label: Text('${unreadCount.valueOrNull ?? 0}'),
                backgroundColor: AppColors.error,
                child: const Icon(Icons.notifications, color: AppColors.lime),
              ),
              label: 'Alerts',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.lime),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
