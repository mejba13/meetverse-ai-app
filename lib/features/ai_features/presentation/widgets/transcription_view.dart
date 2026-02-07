import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/utils/extensions.dart';
import '../providers/ai_provider.dart';

class TranscriptionView extends ConsumerWidget {
  final String meetingId;
  const TranscriptionView({super.key, required this.meetingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transcription = ref.watch(transcriptionProvider(meetingId));

    return transcription.when(
      data: (entries) => entries.isEmpty
          ? const Center(child: Text('No transcription available'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(entry.timestamp.timeOnly, style: AppTypography.monoSmall),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.speaker, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppColors.lime)),
                            const SizedBox(height: 4),
                            Text(entry.text, style: AppTypography.mono),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      loading: () => const Padding(padding: EdgeInsets.all(16), child: ShimmerList(itemCount: 6)),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}
