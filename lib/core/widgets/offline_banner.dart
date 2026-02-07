import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/connectivity_provider.dart';
import '../theme/app_colors.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityProvider);

    final isOffline = connectivity.when(
      data: (online) => !online,
      loading: () => false,
      error: (_, _) => false,
    );

    if (!isOffline) return const SizedBox.shrink();

    return MaterialBanner(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      backgroundColor: AppColors.warning.withValues(alpha: 0.15),
      content: const Row(
        children: [
          Icon(Icons.wifi_off, color: AppColors.warning, size: 20),
          SizedBox(width: 8),
          Text(
            'You are offline. Some features may be unavailable.',
            style: TextStyle(color: AppColors.warning, fontSize: 13),
          ),
        ],
      ),
      actions: const [SizedBox.shrink()],
    );
  }
}
