import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:livekit_client/livekit_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_avatar.dart';

class ParticipantTile extends StatelessWidget {
  final Participant participant;
  final bool isActiveSpeaker;

  const ParticipantTile({super.key, required this.participant, this.isActiveSpeaker = false});

  @override
  Widget build(BuildContext context) {
    final videoTrack = participant.videoTrackPublications.where((t) => t.source == TrackSource.camera).firstOrNull;
    final hasVideo = videoTrack?.subscribed == true && videoTrack?.track != null;
    final isMuted = participant.audioTrackPublications.every((t) => t.muted);
    final name = participant.name.isNotEmpty ? participant.name : (participant.identity.isNotEmpty ? participant.identity : 'Unknown');
    final isLocal = participant is LocalParticipant;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    Widget tile = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActiveSpeaker ? AppColors.lime : AppColors.border,
          width: isActiveSpeaker ? 2.5 : 1,
        ),
        boxShadow: isActiveSpeaker
            ? [BoxShadow(color: AppColors.lime.withValues(alpha: 0.4), blurRadius: 16, spreadRadius: 2)]
            : null,
        color: AppColors.carbon,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video or avatar
          if (hasVideo)
            VideoTrackRenderer(videoTrack!.track as VideoTrack)
          else
            Center(
              child: AppAvatar(name: name, size: 64),
            ),

          // Bottom gradient
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [AppColors.ink.withValues(alpha: 0.8), Colors.transparent],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isLocal ? '$name (You)' : name,
                      style: Theme.of(context).textTheme.labelSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isMuted)
                    _buildMuteIndicator(reduceMotion),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (!reduceMotion) {
      tile = tile.animate().fadeIn(duration: 300.ms).scaleXY(begin: 0.85, end: 1.0, duration: 400.ms, curve: Curves.easeOutBack);
    }

    return tile;
  }

  Widget _buildMuteIndicator(bool reduceMotion) {
    final indicator = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.8),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.mic_off, size: 12, color: Colors.white),
    );

    if (reduceMotion) return indicator;
    return indicator.animate().scaleXY(begin: 0, end: 1.0, duration: 300.ms, curve: Curves.elasticOut);
  }
}
