import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/router/route_names.dart';
import '../providers/meeting_provider.dart';

class PreJoinScreen extends ConsumerStatefulWidget {
  final String meetingId;
  const PreJoinScreen({super.key, required this.meetingId});

  @override
  ConsumerState<PreJoinScreen> createState() => _PreJoinScreenState();
}

class _PreJoinScreenState extends ConsumerState<PreJoinScreen> {
  bool _micEnabled = true;
  bool _cameraEnabled = true;

  @override
  Widget build(BuildContext context) {
    final meetingAsync = ref.watch(meetingDetailProvider(widget.meetingId));
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('Join Meeting'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Camera preview area
              Expanded(
                child: _buildCameraPreview(reduceMotion),
              ),
              AppSpacing.sectionGap,

              // Meeting info
              meetingAsync.when(
                data: (meeting) => AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(meeting.title, style: Theme.of(context).textTheme.titleMedium),
                            if (meeting.meetingCode != null) ...[
                              const SizedBox(height: 4),
                              Text('Code: ${meeting.meetingCode}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                            ],
                          ],
                        ),
                      ),
                      Text('${meeting.participantCount} joined', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.lime)),
                    ],
                  ),
                ),
                loading: () => const ShimmerLoading(height: 60),
                error: (e, _) => Text('Error: $e'),
              ),
              AppSpacing.sectionGap,

              // Device controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDeviceToggle(
                    reduceMotion: reduceMotion,
                    index: 0,
                    child: _DeviceToggle(
                      icon: _micEnabled ? Icons.mic : Icons.mic_off,
                      label: _micEnabled ? 'Mic On' : 'Mic Off',
                      isEnabled: _micEnabled,
                      onTap: () => setState(() => _micEnabled = !_micEnabled),
                    ),
                  ),
                  const SizedBox(width: 24),
                  _buildDeviceToggle(
                    reduceMotion: reduceMotion,
                    index: 1,
                    child: _DeviceToggle(
                      icon: _cameraEnabled ? Icons.videocam : Icons.videocam_off,
                      label: _cameraEnabled ? 'Cam On' : 'Cam Off',
                      isEnabled: _cameraEnabled,
                      onTap: () => setState(() => _cameraEnabled = !_cameraEnabled),
                    ),
                  ),
                ],
              ),
              AppSpacing.sectionGap,

              // Join button
              _buildJoinButton(reduceMotion),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview(bool reduceMotion) {
    final preview = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.carbon,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: _cameraEnabled
          ? const Center(child: Icon(Icons.videocam, size: 64, color: AppColors.textTertiary))
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [AppColors.purple, AppColors.purpleDark]),
                    ),
                    child: const Icon(Icons.videocam_off, size: 36, color: AppColors.textPrimary),
                  ),
                  AppSpacing.itemGap,
                  Text('Camera is off', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
    );

    if (reduceMotion) return preview;
    return preview.animate().fadeIn(duration: 400.ms).scaleXY(begin: 0.95, end: 1.0, duration: 400.ms, curve: Curves.easeOut);
  }

  Widget _buildDeviceToggle({required bool reduceMotion, required int index, required Widget child}) {
    if (reduceMotion) return child;
    return child.animate().scaleXY(begin: 0.5, end: 1.0, duration: 400.ms, delay: Duration(milliseconds: index * 100), curve: Curves.easeOutBack).fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 100));
  }

  Widget _buildJoinButton(bool reduceMotion) {
    final button = AppButton(
      label: 'Join Now',
      onPressed: () => context.pushReplacement(RouteNames.meetingRoomPath(widget.meetingId)),
      icon: Icons.videocam,
    );

    if (reduceMotion) return button;
    return button.animate().fadeIn(duration: 300.ms, delay: 500.ms).slideY(begin: 0.1, end: 0, duration: 300.ms, delay: 500.ms);
  }
}

class _DeviceToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isEnabled;
  final VoidCallback onTap;

  const _DeviceToggle({required this.icon, required this.label, required this.isEnabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isEnabled ? AppColors.lime.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
              border: Border.all(color: isEnabled ? AppColors.lime : AppColors.error),
            ),
            child: Icon(icon, color: isEnabled ? AppColors.lime : AppColors.error),
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
