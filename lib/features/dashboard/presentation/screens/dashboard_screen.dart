import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/stats_card.dart';
import '../widgets/meeting_tile.dart';
import '../widgets/quick_actions.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final upcoming = ref.watch(upcomingMeetingsProvider);
    final recent = ref.watch(recentMeetingsProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('MeetVerse', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.lime)),
            const SizedBox(width: 4),
            Text('AI', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.purple)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textSecondary),
            onPressed: () => context.push(RouteNames.search),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.lime,
        backgroundColor: AppColors.carbon,
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(upcomingMeetingsProvider);
          ref.invalidate(recentMeetingsProvider);
        },
        child: ListView(
          padding: AppSpacing.pagePadding,
          children: [
            AppSpacing.itemGap,
            // Stats
            stats.when(
              data: (s) => Row(
                children: [
                  Expanded(child: _staggerCard(reduceMotion, 0, StatsCard(label: 'Meetings', value: '${s.totalMeetings}', icon: Icons.videocam))),
                  const SizedBox(width: 12),
                  Expanded(child: _staggerCard(reduceMotion, 1, StatsCard(label: 'Hours', value: '${s.hoursInMeetings}', icon: Icons.schedule))),
                  const SizedBox(width: 12),
                  Expanded(child: _staggerCard(reduceMotion, 2, StatsCard(label: 'Actions', value: '${s.actionItemsCompleted}', icon: Icons.check_circle))),
                ],
              ),
              loading: () => const ShimmerLoading(height: 100),
              error: (e, _) => const SizedBox.shrink(),
            ),
            AppSpacing.sectionGap,

            // Quick Actions
            const QuickActions(),
            AppSpacing.sectionGap,

            // Upcoming
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionHeader(reduceMotion, context, 'Upcoming'),
                TextButton(onPressed: () {}, child: const Text('See All')),
              ],
            ),
            AppSpacing.smallGap,
            upcoming.when(
              data: (meetings) => meetings.isEmpty
                  ? const EmptyState(icon: Icons.event, title: 'No upcoming meetings', subtitle: 'Create or schedule a new meeting to get started')
                  : Column(children: meetings.take(3).indexed.map((e) {
                      final (i, m) = e;
                      final tile = Padding(padding: const EdgeInsets.only(bottom: 12), child: MeetingTile(meeting: m));
                      if (reduceMotion) return tile;
                      return tile.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: i * 50)).slideX(begin: 0.03, end: 0, duration: 300.ms, delay: Duration(milliseconds: i * 50));
                    }).toList()),
              loading: () => const ShimmerList(itemCount: 2, itemHeight: 80),
              error: (e, _) => Text('Error: $e', style: const TextStyle(color: AppColors.error)),
            ),
            AppSpacing.sectionGap,

            // Recent
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionHeader(reduceMotion, context, 'Recent'),
                TextButton(onPressed: () {}, child: const Text('See All')),
              ],
            ),
            AppSpacing.smallGap,
            recent.when(
              data: (meetings) => meetings.isEmpty
                  ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No recent meetings')))
                  : Column(children: meetings.take(5).indexed.map((e) {
                      final (i, m) = e;
                      final tile = Padding(padding: const EdgeInsets.only(bottom: 12), child: MeetingTile(meeting: m));
                      if (reduceMotion) return tile;
                      return tile.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: i * 50)).slideX(begin: 0.03, end: 0, duration: 300.ms, delay: Duration(milliseconds: i * 50));
                    }).toList()),
              loading: () => const ShimmerList(itemCount: 3, itemHeight: 80),
              error: (e, _) => Text('Error: $e', style: const TextStyle(color: AppColors.error)),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _staggerCard(bool reduceMotion, int index, Widget child) {
    if (reduceMotion) return child;
    return child.animate().fadeIn(duration: 300.ms, delay: Duration(milliseconds: index * 60)).slideY(begin: 0.05, end: 0, duration: 300.ms, delay: Duration(milliseconds: index * 60));
  }

  Widget _sectionHeader(bool reduceMotion, BuildContext context, String text) {
    final header = Text(text, style: Theme.of(context).textTheme.titleMedium);
    if (reduceMotion) return header;
    return header.animate().fadeIn(duration: 300.ms).slideX(begin: -0.05, end: 0, duration: 300.ms);
  }
}
