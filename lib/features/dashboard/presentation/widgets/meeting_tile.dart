import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/pulse_dot.dart';
import '../../../../core/utils/extensions.dart';
import '../../data/models/meeting_model.dart';

class MeetingTile extends StatelessWidget {
  final MeetingModel meeting;

  const MeetingTile({super.key, required this.meeting});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () {
        if (meeting.isLive) {
          context.push(RouteNames.preJoinPath(meeting.id));
        } else if (meeting.isEnded) {
          context.push(RouteNames.aiSummaryPath(meeting.id));
        }
      },
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: meeting.isLive ? AppColors.lime.withValues(alpha: 0.15) : AppColors.graphite,
              borderRadius: BorderRadius.circular(12),
              boxShadow: meeting.isLive
                  ? [BoxShadow(color: AppColors.lime.withValues(alpha: 0.2), blurRadius: 12, spreadRadius: 1)]
                  : null,
            ),
            child: Icon(
              meeting.isLive ? Icons.videocam : meeting.isScheduled ? Icons.event : Icons.history,
              color: meeting.isLive ? AppColors.lime : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meeting.title, style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (meeting.hostName != null) ...[
                      Text(meeting.hostName!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      meeting.scheduledAt?.smartDate ?? meeting.createdAt.relative,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (meeting.isLive)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PulseDot(size: 6, color: AppColors.success),
                const SizedBox(width: 6),
                Text('LIVE', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.success, fontWeight: FontWeight.w600)),
              ],
            )
          else if (meeting.isScheduled)
            const AppBadge(label: 'Scheduled', variant: BadgeVariant.purple)
          else
            Text('${meeting.participantCount}p', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}
