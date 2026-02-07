import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/utils/extensions.dart';
import '../../data/models/action_item_model.dart';
import '../providers/action_items_provider.dart';

class ActionItemsScreen extends ConsumerWidget {
  const ActionItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(actionItemsProvider);
    final filter = ref.watch(actionItemsFilterProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(title: const Text('Action Items')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.ink,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(label: 'All', isSelected: filter == null, onTap: () => ref.read(actionItemsFilterProvider.notifier).state = null),
                const SizedBox(width: 8),
                _FilterChip(label: 'Pending', isSelected: filter == 'pending', onTap: () => ref.read(actionItemsFilterProvider.notifier).state = 'pending'),
                const SizedBox(width: 8),
                _FilterChip(label: 'In Progress', isSelected: filter == 'in_progress', onTap: () => ref.read(actionItemsFilterProvider.notifier).state = 'in_progress'),
                const SizedBox(width: 8),
                _FilterChip(label: 'Completed', isSelected: filter == 'completed', onTap: () => ref.read(actionItemsFilterProvider.notifier).state = 'completed'),
              ],
            ),
          ),
          // List
          Expanded(
            child: RefreshIndicator(
              color: AppColors.lime,
              onRefresh: () async => ref.invalidate(actionItemsProvider),
              child: items.when(
                data: (list) => list.isEmpty
                    ? const EmptyState(icon: Icons.check_circle_outline, title: 'No action items', subtitle: 'Action items from meetings will appear here')
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final item = list[index];
                          Widget tile = Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Dismissible(
                              key: Key(item.id),
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.only(left: 20),
                                decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                                child: const Icon(Icons.check, color: AppColors.success),
                              ),
                              secondaryBackground: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                                child: const Icon(Icons.delete, color: AppColors.error),
                              ),
                              confirmDismiss: (direction) async {
                                if (direction == DismissDirection.startToEnd) {
                                  await ref.read(actionItemsRepositoryProvider).complete(item.id);
                                  ref.invalidate(actionItemsProvider);
                                  return false;
                                } else {
                                  await ref.read(actionItemsRepositoryProvider).delete(item.id);
                                  ref.invalidate(actionItemsProvider);
                                  return true;
                                }
                              },
                              child: _ActionItemTile(item: item),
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
                loading: () => const Padding(padding: EdgeInsets.all(16), child: ShimmerList(itemCount: 5)),
                error: (e, _) => ErrorState(message: e.toString(), onRetry: () => ref.invalidate(actionItemsProvider)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Action Item'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(hintText: 'Action item title'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await ref.read(actionItemsRepositoryProvider).create({'title': titleController.text.trim(), 'meetingId': '', 'priority': 'medium'});
              ref.invalidate(actionItemsProvider);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.lime.withValues(alpha: 0.15) : AppColors.carbon,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.lime : AppColors.border),
        ),
        child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: isSelected ? AppColors.lime : AppColors.textSecondary)),
      ),
    );
  }
}

class _ActionItemTile extends StatelessWidget {
  final ActionItemModel item;
  const _ActionItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: _priorityColor(item.priority),
              borderRadius: BorderRadius.circular(2),
              boxShadow: item.priority == 'urgent'
                  ? [BoxShadow(color: AppColors.error.withValues(alpha: 0.4), blurRadius: 8, spreadRadius: 1)]
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    decoration: item.isCompleted ? TextDecoration.lineThrough : null,
                    color: item.isCompleted ? AppColors.textTertiary : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    AppBadge(label: item.priority.toUpperCase(), variant: _priorityBadge(item.priority)),
                    const SizedBox(width: 8),
                    if (item.assigneeName != null)
                      Text(item.assigneeName!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary)),
                    if (item.dueDate != null) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.schedule, size: 12, color: item.isOverdue ? AppColors.error : AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(
                        item.dueDate!.dayMonth,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: item.isOverdue ? AppColors.error : AppColors.textTertiary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (item.isCompleted)
            const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                .animate()
                .scaleXY(begin: 0, end: 1.0, duration: 300.ms, curve: Curves.elasticOut),
        ],
      ),
    );
  }

  Color _priorityColor(String p) => switch (p) {
    'urgent' => AppColors.error,
    'high' => AppColors.warning,
    'medium' => AppColors.info,
    'low' => AppColors.textTertiary,
    _ => AppColors.textTertiary,
  };

  BadgeVariant _priorityBadge(String p) => switch (p) {
    'urgent' => BadgeVariant.error,
    'high' => BadgeVariant.warning,
    'medium' => BadgeVariant.neutral,
    'low' => BadgeVariant.neutral,
    _ => BadgeVariant.neutral,
  };
}
