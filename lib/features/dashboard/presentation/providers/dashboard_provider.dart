import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/dashboard_remote_datasource.dart';
import '../../data/models/meeting_model.dart';
import '../../data/repositories/dashboard_repository_impl.dart';

final dashboardRemoteDatasourceProvider = Provider<DashboardRemoteDatasource>((ref) {
  return DashboardRemoteDatasource(ref.watch(dioClientProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(dashboardRemoteDatasourceProvider));
});

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) {
  return ref.watch(dashboardRepositoryProvider).getStats();
});

final upcomingMeetingsProvider = FutureProvider<List<MeetingModel>>((ref) {
  return ref.watch(dashboardRepositoryProvider).getUpcomingMeetings();
});

final recentMeetingsProvider = FutureProvider<List<MeetingModel>>((ref) {
  return ref.watch(dashboardRepositoryProvider).getRecentMeetings();
});

// Meeting tab index for the meeting list
final meetingTabIndexProvider = StateProvider<int>((ref) => 0);
