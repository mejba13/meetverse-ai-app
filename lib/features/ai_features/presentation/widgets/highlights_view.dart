import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/utils/extensions.dart';
import '../providers/ai_provider.dart';

class HighlightsView extends ConsumerWidget {
  final String meetingId;
  const HighlightsView({super.key, required this.meetingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlights = ref.watch(highlightsProvider(meetingId));

    return highlights.when(
      data: (items) => items.isEmpty
          ? const Center(child: Text('No highlights yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final h = items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    borderColor: _typeColor(h.type).withValues(alpha: 0.3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(_typeIcon(h.type), color: _typeColor(h.type), size: 18),
                            const SizedBox(width: 8),
                            AppBadge(label: _typeLabel(h.type), variant: _typeBadgeVariant(h.type)),
                            const Spacer(),
                            Text(h.timestamp.timeOnly, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(h.content, style: Theme.of(context).textTheme.bodyMedium),
                        if (h.speaker != null) ...[
                          const SizedBox(height: 6),
                          Text('— ${h.speaker}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary, fontStyle: FontStyle.italic)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
      loading: () => const Padding(padding: EdgeInsets.all(16), child: ShimmerList(itemCount: 4)),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Color _typeColor(String type) => switch (type) {
    'decision' => AppColors.purple,
    'key_moment' => AppColors.lime,
    'quote' => AppColors.info,
    'question' => AppColors.warning,
    'topic_change' => AppColors.success,
    _ => AppColors.textSecondary,
  };

  IconData _typeIcon(String type) => switch (type) {
    'decision' => Icons.gavel,
    'key_moment' => Icons.star,
    'quote' => Icons.format_quote,
    'question' => Icons.help_outline,
    'topic_change' => Icons.swap_horiz,
    _ => Icons.bookmark,
  };

  String _typeLabel(String type) => switch (type) {
    'decision' => 'Decision',
    'key_moment' => 'Key Moment',
    'quote' => 'Quote',
    'question' => 'Question',
    'topic_change' => 'Topic',
    _ => type,
  };

  BadgeVariant _typeBadgeVariant(String type) => switch (type) {
    'decision' => BadgeVariant.purple,
    'key_moment' => BadgeVariant.lime,
    'quote' => BadgeVariant.neutral,
    'question' => BadgeVariant.warning,
    'topic_change' => BadgeVariant.success,
    _ => BadgeVariant.neutral,
  };
}
