import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/router/route_names.dart';
import '../../data/models/search_result_model.dart';
import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchQueryProvider.notifier).state = value.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final filter = ref.watch(searchFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search meetings, transcripts, actions...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor: Colors.transparent,
            filled: true,
          ),
          onChanged: _onSearchChanged,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                ref.read(searchQueryProvider.notifier).state = '';
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: filter == null,
                  onTap: () =>
                      ref.read(searchFilterProvider.notifier).state = null,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Meetings',
                  isSelected: filter == 'meeting',
                  onTap: () => ref
                      .read(searchFilterProvider.notifier)
                      .state = 'meeting',
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Transcripts',
                  isSelected: filter == 'transcript',
                  onTap: () => ref
                      .read(searchFilterProvider.notifier)
                      .state = 'transcript',
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Actions',
                  isSelected: filter == 'action_item',
                  onTap: () => ref
                      .read(searchFilterProvider.notifier)
                      .state = 'action_item',
                ),
              ],
            ),
          ),
          // Results
          Expanded(
            child: results.when(
              data: (items) {
                if (ref.read(searchQueryProvider).isEmpty) {
                  return const EmptyState(
                    icon: Icons.search,
                    title: 'Search MeetVerse',
                    subtitle:
                        'Find meetings, transcripts, and action items',
                  );
                }
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.search_off,
                    title: 'No results found',
                    subtitle: 'Try a different search term',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _SearchResultTile(result: item),
                    );
                  },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: ShimmerList(itemCount: 5),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.lime.withValues(alpha: 0.15)
              : AppColors.carbon,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? AppColors.lime : AppColors.border),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color:
                    isSelected ? AppColors.lime : AppColors.textSecondary,
              ),
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  final SearchResultModel result;

  const _SearchResultTile({required this.result});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () {
        if (result.meetingId != null) {
          context.push(RouteNames.aiSummaryPath(result.meetingId!));
        }
      },
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _typeColor(result.type).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_typeIcon(result.type),
                color: _typeColor(result.type), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (result.subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    result.subtitle!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (result.snippet != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    result.snippet!,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textTertiary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _typeColor(String type) => switch (type) {
        'meeting' => AppColors.lime,
        'transcript' => AppColors.purple,
        'action_item' => AppColors.warning,
        'user' => AppColors.info,
        _ => AppColors.textSecondary,
      };

  IconData _typeIcon(String type) => switch (type) {
        'meeting' => Icons.videocam,
        'transcript' => Icons.subtitles,
        'action_item' => Icons.check_circle_outline,
        'user' => Icons.person,
        _ => Icons.search,
      };
}
