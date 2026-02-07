import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/pulse_dot.dart';
import '../providers/livekit_provider.dart';
import '../providers/meeting_provider.dart';
import '../widgets/participant_grid.dart';
import '../widgets/meeting_controls.dart';

class MeetingRoomScreen extends ConsumerStatefulWidget {
  final String meetingId;
  const MeetingRoomScreen({super.key, required this.meetingId});

  @override
  ConsumerState<MeetingRoomScreen> createState() => _MeetingRoomScreenState();
}

class _MeetingRoomScreenState extends ConsumerState<MeetingRoomScreen> {
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _connectToRoom();
  }

  Future<void> _connectToRoom() async {
    try {
      final token = await ref.read(meetingRepositoryProvider).getLivekitToken(widget.meetingId);
      await ref.read(liveKitProvider.notifier).connect(
        url: 'wss://livekit.meetverse.ai',
        token: token,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to connect: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lkState = ref.watch(liveKitProvider);

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => setState(() => _showControls = !_showControls),
          child: Stack(
            children: [
              // Participant grid
              ParticipantGrid(
                room: lkState.room,
                activeSpeakerId: lkState.activeSpeakerId,
              ),

              // Top bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _showControls ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: IgnorePointer(
                    ignoring: !_showControls,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.ink.withValues(alpha: 0.9), Colors.transparent],
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Meeting Room', style: Theme.of(context).textTheme.titleSmall),
                                Text(
                                  '${lkState.participantCount} participant${lkState.participantCount != 1 ? 's' : ''}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (lkState.isRecording)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const PulseDot(size: 8, color: AppColors.error),
                                  const SizedBox(width: 6),
                                  Text('REC', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.error)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Controls bar
              if (_showControls)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: MeetingControls(
                    meetingId: widget.meetingId,
                    onLeave: () async {
                      await ref.read(liveKitProvider.notifier).disconnect();
                      await ref.read(meetingRepositoryProvider).leaveMeeting(widget.meetingId);
                      if (context.mounted) context.go(RouteNames.dashboard);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
