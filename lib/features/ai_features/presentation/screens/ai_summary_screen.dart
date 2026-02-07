import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/error_state.dart';
import '../providers/ai_provider.dart';
import '../widgets/transcription_view.dart';
import '../widgets/highlights_view.dart';
import '../widgets/copilot_panel.dart';

class AiSummaryScreen extends ConsumerStatefulWidget {
  final String meetingId;
  const AiSummaryScreen({super.key, required this.meetingId});

  @override
  ConsumerState<AiSummaryScreen> createState() => _AiSummaryScreenState();
}

class _AiSummaryScreenState extends ConsumerState<AiSummaryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(aiSummaryProvider(widget.meetingId));
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Insights'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: AppColors.purple),
            onPressed: () async {
              await ref.read(aiRepositoryProvider).generateSummary(widget.meetingId);
              ref.invalidate(aiSummaryProvider(widget.meetingId));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Summary'),
            Tab(text: 'Transcript'),
            Tab(text: 'Highlights'),
            Tab(text: 'Copilot'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Summary Tab
          summary.when(
            data: (s) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _maybeAnimate(reduceMotion, 0,
                  AppBadge(label: s.format.toUpperCase(), variant: BadgeVariant.purple),
                ),
                AppSpacing.itemGap,
                _maybeAnimate(reduceMotion, 1,
                  Text(s.content, style: Theme.of(context).textTheme.bodyLarge),
                ),
                if (s.keyPoints.isNotEmpty) ...[
                  AppSpacing.sectionGap,
                  _maybeAnimate(reduceMotion, 2,
                    Text('Key Points', style: Theme.of(context).textTheme.titleMedium),
                  ),
                  AppSpacing.smallGap,
                  ...s.keyPoints.indexed.map((e) {
                    final (i, p) = e;
                    return _maybeAnimate(reduceMotion, 3 + i,
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.arrow_right, color: AppColors.lime, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text(p, style: Theme.of(context).textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
                if (s.decisions.isNotEmpty) ...[
                  AppSpacing.sectionGap,
                  Text('Decisions', style: Theme.of(context).textTheme.titleMedium),
                  AppSpacing.smallGap,
                  ...s.decisions.indexed.map((e) {
                    final (i, d) = e;
                    final card = Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        padding: const EdgeInsets.all(12),
                        borderColor: AppColors.purple.withValues(alpha: 0.3),
                        child: Row(
                          children: [
                            const Icon(Icons.gavel, color: AppColors.purple, size: 18),
                            const SizedBox(width: 10),
                            Expanded(child: Text(d, style: Theme.of(context).textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                    );
                    if (reduceMotion) return card;
                    return card.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: i * 50)).slideX(begin: 0.03, end: 0, duration: 300.ms, delay: Duration(milliseconds: i * 50));
                  }),
                ],
              ],
            ),
            loading: () => const Padding(padding: EdgeInsets.all(16), child: ShimmerList(itemCount: 4)),
            error: (e, _) => ErrorState(message: e.toString(), onRetry: () => ref.invalidate(aiSummaryProvider(widget.meetingId))),
          ),

          // Transcript Tab
          TranscriptionView(meetingId: widget.meetingId),

          // Highlights Tab
          HighlightsView(meetingId: widget.meetingId),

          // Copilot Tab
          CopilotPanel(meetingId: widget.meetingId),
        ],
      ),
    );
  }

  Widget _maybeAnimate(bool reduceMotion, int index, Widget child) {
    if (reduceMotion) return child;
    return child.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 50)).slideY(begin: 0.03, end: 0, duration: 300.ms, delay: Duration(milliseconds: index * 50));
  }
}
