import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import '../../../../core/theme/app_colors.dart';
import 'participant_tile.dart';

class ParticipantGrid extends StatelessWidget {
  final Room? room;
  final String? activeSpeakerId;

  const ParticipantGrid({super.key, this.room, this.activeSpeakerId});

  @override
  Widget build(BuildContext context) {
    if (room == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.lime));
    }

    final participants = <Participant>[
      room!.localParticipant!,
      ...room!.remoteParticipants.values,
    ];

    if (participants.isEmpty) {
      return const Center(child: Text('Waiting for participants...'));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = participants.length;
        final columns = count <= 1 ? 1 : count <= 4 ? 2 : 3;
        final rows = (count / columns).ceil();

        return GridView.builder(
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: constraints.maxWidth / columns / (constraints.maxHeight / rows),
          ),
          itemCount: count,
          itemBuilder: (context, index) {
            final participant = participants[index];
            final isActive = participant.identity == activeSpeakerId;
            return ParticipantTile(
              participant: participant,
              isActiveSpeaker: isActive,
            );
          },
        );
      },
    );
  }
}
