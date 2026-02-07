import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../providers/livekit_provider.dart';

class MeetingControls extends ConsumerWidget {
  final String meetingId;
  final VoidCallback onLeave;

  const MeetingControls({super.key, required this.meetingId, required this.onLeave});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lkState = ref.watch(liveKitProvider);
    final notifier = ref.read(liveKitProvider.notifier);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget controls = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [AppColors.ink.withValues(alpha: 0.95), Colors.transparent],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: lkState.isMicEnabled ? Icons.mic : Icons.mic_off,
            label: 'Mic',
            isActive: lkState.isMicEnabled,
            onTap: notifier.toggleMicrophone,
          ),
          _ControlButton(
            icon: lkState.isCameraEnabled ? Icons.videocam : Icons.videocam_off,
            label: 'Camera',
            isActive: lkState.isCameraEnabled,
            onTap: notifier.toggleCamera,
          ),
          _ControlButton(
            icon: Icons.screen_share,
            label: 'Share',
            isActive: lkState.isScreenSharing,
            onTap: notifier.toggleScreenShare,
          ),
          _ControlButton(
            icon: Icons.chat_bubble_outline,
            label: 'Chat',
            isActive: false,
            onTap: () => context.push(RouteNames.meetingChatPath(meetingId)),
          ),
          _ControlButton(
            icon: Icons.more_horiz,
            label: 'More',
            isActive: false,
            onTap: () => _showMoreMenu(context, ref),
          ),
          // Leave button
          _LeaveButton(onTap: () => _confirmLeave(context)),
        ],
      ),
    );

    if (!reduceMotion) {
      controls = controls.animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0, duration: 400.ms, curve: Curves.easeOut);
    }

    return controls;
  }

  void _showMoreMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.fiber_manual_record, color: AppColors.error),
              title: const Text('Recording'),
              onTap: () { Navigator.pop(ctx); },
            ),
            ListTile(
              leading: const Icon(Icons.auto_awesome, color: AppColors.purple),
              title: const Text('AI Features'),
              onTap: () {
                Navigator.pop(ctx);
                context.push(RouteNames.aiSummaryPath(meetingId));
              },
            ),
            ListTile(
              leading: const Icon(Icons.people, color: AppColors.lime),
              title: const Text('Participants'),
              onTap: () { Navigator.pop(ctx); },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLeave(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave Meeting?'),
        content: const Text('Are you sure you want to leave this meeting?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () { Navigator.pop(ctx); onLeave(); },
            child: const Text('Leave', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ControlButton({required this.icon, required this.label, required this.isActive, required this.onTap});

  @override
  State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _scale = 0.9),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isActive ? AppColors.lime.withValues(alpha: 0.15) : AppColors.graphite,
                border: Border.all(color: widget.isActive ? AppColors.lime.withValues(alpha: 0.3) : AppColors.border),
                boxShadow: widget.isActive
                    ? [BoxShadow(color: AppColors.lime.withValues(alpha: 0.2), blurRadius: 12, spreadRadius: 1)]
                    : null,
              ),
              child: Icon(widget.icon, color: widget.isActive ? AppColors.lime : AppColors.textSecondary, size: 22),
            ),
            const SizedBox(height: 4),
            Text(widget.label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _LeaveButton extends StatefulWidget {
  final VoidCallback onTap;
  const _LeaveButton({required this.onTap});

  @override
  State<_LeaveButton> createState() => _LeaveButtonState();
}

class _LeaveButtonState extends State<_LeaveButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _scale = 0.9),
      onTapUp: (_) => setState(() => _scale = 1.0),
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.error,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: AppColors.error.withValues(alpha: 0.3), blurRadius: 12, spreadRadius: 1),
            ],
          ),
          child: const Icon(Icons.call_end, color: Colors.white),
        ),
      ),
    );
  }
}
