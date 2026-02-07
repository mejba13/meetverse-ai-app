import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/app_card.dart';

class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Preferences')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.headlineSmall),
          AppSpacing.smallGap,
          const AppCard(
            child: SwitchListTile(
              title: Text('Dark Mode'),
              subtitle: Text('Always on (premium dark theme)'),
              value: true,
              onChanged: null,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          AppSpacing.sectionGap,

          Text('Notifications', style: Theme.of(context).textTheme.headlineSmall),
          AppSpacing.smallGap,
          AppCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  value: prefs.notificationsEnabled,
                  onChanged: (val) => prefs.setNotificationsEnabled(val),
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(color: AppColors.border),
                SwitchListTile(
                  title: const Text('Meeting Reminders'),
                  value: true,
                  onChanged: (val) {},
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          AppSpacing.sectionGap,

          Text('Security', style: Theme.of(context).textTheme.headlineSmall),
          AppSpacing.smallGap,
          AppCard(
            child: SwitchListTile(
              title: const Text('Biometric Authentication'),
              subtitle: const Text('Use fingerprint or Face ID'),
              value: false,
              onChanged: (val) {},
              contentPadding: EdgeInsets.zero,
            ),
          ),
          AppSpacing.sectionGap,

          Text('General', style: Theme.of(context).textTheme.headlineSmall),
          AppSpacing.smallGap,
          AppCard(
            child: ListTile(
              title: const Text('Timezone'),
              subtitle: Text(prefs.timezone),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
              contentPadding: EdgeInsets.zero,
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}
