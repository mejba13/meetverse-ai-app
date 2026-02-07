import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/router/route_names.dart';
import '../providers/dashboard_provider.dart';

class QuickActions extends ConsumerWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Row(
      children: [
        Expanded(
          child: _buildAction(
            reduceMotion: reduceMotion,
            index: 0,
            child: _ActionButton(
              icon: Icons.videocam,
              label: 'New Meeting',
              color: AppColors.lime,
              onTap: () => _showCreateDialog(context, ref),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildAction(
            reduceMotion: reduceMotion,
            index: 1,
            child: _ActionButton(
              icon: Icons.login,
              label: 'Join',
              color: AppColors.purple,
              onTap: () => _showJoinDialog(context, ref),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildAction(
            reduceMotion: reduceMotion,
            index: 2,
            child: _ActionButton(
              icon: Icons.calendar_today,
              label: 'Schedule',
              color: AppColors.info,
              onTap: () => _showScheduleDialog(context, ref),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAction({required bool reduceMotion, required int index, required Widget child}) {
    if (reduceMotion) return child;
    return child.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 80)).slideY(begin: 0.1, end: 0, duration: 300.ms, delay: Duration(milliseconds: index * 80));
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Meeting'),
        content: AppTextField(hint: 'Meeting title', controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final meeting = await ref.read(dashboardRepositoryProvider).createMeeting(title: controller.text.trim());
              if (context.mounted) context.push(RouteNames.preJoinPath(meeting.id));
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showJoinDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Join Meeting'),
        content: AppTextField(hint: 'Enter meeting code', controller: controller, prefixIcon: Icons.tag),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              final meeting = await ref.read(dashboardRepositoryProvider).joinByCode(code: controller.text.trim());
              if (context.mounted) context.push(RouteNames.preJoinPath(meeting.id));
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  void _showScheduleDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(hours: 1));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule Meeting'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(hint: 'Meeting title', controller: titleController),
            AppSpacing.itemGap,
            ListTile(
              leading: const Icon(Icons.calendar_today, color: AppColors.lime),
              title: const Text('Pick date & time'),
              contentPadding: EdgeInsets.zero,
              onTap: () async {
                final date = await showDatePicker(context: ctx, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                if (date != null && ctx.mounted) {
                  final time = await showTimePicker(context: ctx, initialTime: TimeOfDay.now());
                  if (time != null) {
                    selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                  }
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await ref.read(dashboardRepositoryProvider).scheduleMeeting(
                title: titleController.text.trim(),
                scheduledAt: selectedDate,
              );
              ref.invalidate(upcomingMeetingsProvider);
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _scale = 0.95),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.color.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Icon(widget.icon, color: widget.color, size: 28),
              const SizedBox(height: 8),
              Text(widget.label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: widget.color)),
            ],
          ),
        ),
      ),
    );
  }
}
