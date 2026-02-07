import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/pulse_dot.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../data/models/notification_model.dart';
import '../providers/notification_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(notificationRepositoryProvider).markAllRead();
              ref.invalidate(notificationsProvider);
              ref.invalidate(unreadNotificationCountProvider);
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.lime,
        onRefresh: () async {
          ref.invalidate(notificationsProvider);
          ref.invalidate(unreadNotificationCountProvider);
        },
        child: notifications.when(
          data: (items) => items.isEmpty
              ? const EmptyState(icon: Icons.notifications_none, title: 'No notifications', subtitle: 'You\'re all caught up!')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final n = items[index];
                    Widget tile = Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _NotificationTile(
                        notification: n,
                        onTap: () async {
                          if (!n.isRead) {
                            await ref.read(notificationRepositoryProvider).markAsRead(n.id);
                            ref.invalidate(notificationsProvider);
                            ref.invalidate(unreadNotificationCountProvider);
                          }
                          if (n.meetingId != null && context.mounted) {
                            context.push(RouteNames.preJoinPath(n.meetingId!));
                          }
                        },
                      ),
                    );

                    if (!reduceMotion) {
                      tile = tile.animate().fadeIn(
                        duration: 300.ms,
                        delay: Duration(milliseconds: index * 50),
                      ).slideX(
                        begin: 0.03,
                        end: 0,
                        duration: 300.ms,
                        delay: Duration(milliseconds: index * 50),
                      );
                    }
                    return tile;
                  },
                ),
          loading: () => const Padding(padding: EdgeInsets.all(16), child: ShimmerList(itemCount: 6)),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  const _NotificationTile({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: notification.isRead ? null : AppColors.lime.withValues(alpha: 0.3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _typeColor(notification.type).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_typeIcon(notification.type), color: _typeColor(notification.type), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: notification.isRead ? FontWeight.w400 : FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!notification.isRead)
                      const PulseDot(size: 8, color: AppColors.lime),
                  ],
                ),
                const SizedBox(height: 4),
                Text(notification.body, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Text(notification.createdAt.relative, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _typeColor(String type) => switch (type) {
    'meeting_invite' => AppColors.lime,
    'meeting_starting' => AppColors.purple,
    'action_item' => AppColors.warning,
    'ai_summary' => AppColors.info,
    _ => AppColors.textSecondary,
  };

  IconData _typeIcon(String type) => switch (type) {
    'meeting_invite' => Icons.videocam,
    'meeting_starting' => Icons.notifications_active,
    'action_item' => Icons.check_circle_outline,
    'ai_summary' => Icons.auto_awesome,
    _ => Icons.info_outline,
  };
}
