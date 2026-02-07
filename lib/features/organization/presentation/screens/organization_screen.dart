import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/utils/extensions.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/org_provider.dart';

class OrganizationScreen extends ConsumerWidget {
  const OrganizationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final orgId = user?.organizationId;

    if (orgId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Organization')),
        body: const Center(child: Text('No organization linked')),
      );
    }

    final org = ref.watch(organizationProvider(orgId));
    final members = ref.watch(orgMembersProvider(orgId));

    return Scaffold(
      appBar: AppBar(title: const Text('Organization')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Org info
          org.when(
            data: (o) => AppCard(
              glassmorphism: true,
              child: Column(
                children: [
                  AppAvatar(name: o.name, imageUrl: o.logoUrl, size: 60),
                  AppSpacing.itemGap,
                  Text(o.name, style: Theme.of(context).textTheme.headlineMedium),
                  AppSpacing.smallGap,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppBadge(label: o.plan.toUpperCase(), variant: BadgeVariant.purple),
                      const SizedBox(width: 12),
                      Text('${o.memberCount} members', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            loading: () => const ShimmerLoading(height: 150),
            error: (e, _) => Text('Error: $e'),
          ),
          AppSpacing.sectionGap,

          Text('Members', style: Theme.of(context).textTheme.headlineSmall),
          AppSpacing.smallGap,
          members.when(
            data: (list) => Column(
              children: list.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: AppAvatar(name: m.name, imageUrl: m.avatarUrl, size: 40),
                  title: Text(m.name),
                  subtitle: Text(m.email, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                  trailing: AppBadge(label: m.role.capitalize, variant: m.role == 'admin' ? BadgeVariant.lime : BadgeVariant.neutral),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  tileColor: AppColors.carbon,
                ),
              )).toList(),
            ),
            loading: () => const ShimmerList(itemCount: 4, itemHeight: 60),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}
