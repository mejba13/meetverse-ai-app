import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Avatar & name
                Center(
                  child: Column(
                    children: [
                      _buildAvatar(reduceMotion, user),
                      AppSpacing.itemGap,
                      _maybeAnimate(
                        reduceMotion, 1,
                        Text(user.name, style: Theme.of(context).textTheme.headlineMedium),
                      ),
                      const SizedBox(height: 4),
                      _maybeAnimate(
                        reduceMotion, 2,
                        Text(user.email, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                ),
                AppSpacing.sectionGap,

                // Menu items
                ...[
                  (Icons.edit, 'Edit Profile', '/profile/edit'),
                  (Icons.settings, 'Preferences', '/profile/preferences'),
                  (Icons.business, 'Organization', '/profile/organization'),
                  (Icons.security, 'Security', ''),
                  (Icons.help_outline, 'Help & Support', ''),
                  (Icons.info_outline, 'About', ''),
                ].indexed.map((e) {
                  final (i, item) = e;
                  final (icon, label, route) = item;
                  return _maybeAnimateSlideX(
                    reduceMotion, i,
                    _MenuItem(
                      icon: icon,
                      label: label,
                      onTap: () {
                        if (route.isNotEmpty) context.go(route);
                      },
                    ),
                  );
                }),
                AppSpacing.sectionGap,

                AppButton(
                  label: 'Sign Out',
                  variant: AppButtonVariant.danger,
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Sign Out'),
                        content: const Text('Are you sure you want to sign out?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await ref.read(authStateProvider.notifier).logout();
                    }
                  },
                ),
                const SizedBox(height: 48),
              ],
            ),
    );
  }

  Widget _buildAvatar(bool reduceMotion, dynamic user) {
    final avatar = AppAvatar(name: user.name, imageUrl: user.avatarUrl, size: 80, showBorder: true);
    if (reduceMotion) return avatar;
    return avatar.animate().scaleXY(begin: 0.5, end: 1.0, duration: 500.ms, curve: Curves.elasticOut).fadeIn(duration: 300.ms);
  }

  Widget _maybeAnimate(bool reduceMotion, int index, Widget child) {
    if (reduceMotion) return child;
    return child.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 80)).slideY(begin: 0.05, end: 0, duration: 300.ms, delay: Duration(milliseconds: index * 80));
  }

  Widget _maybeAnimateSlideX(bool reduceMotion, int index, Widget child) {
    if (reduceMotion) return child;
    return child.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 50)).slideX(begin: -0.03, end: 0, duration: 300.ms, delay: Duration(milliseconds: index * 50));
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textSecondary),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap,
      ),
    );
  }
}
