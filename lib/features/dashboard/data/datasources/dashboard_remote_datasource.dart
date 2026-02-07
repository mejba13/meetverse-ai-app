import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/meeting_model.dart';

class DashboardRemoteDatasource {
  final DioClient _client;

  DashboardRemoteDatasource(this._client);

  Future<DashboardStats> getStats() async {
    return _client.get(
      ApiEndpoints.dashboardStats,
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return DashboardStats.fromJson(d);
      },
    );
  }

  Future<List<MeetingModel>> getUpcomingMeetings() async {
    return _client.get(
      ApiEndpoints.upcomingMeetings,
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => MeetingModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<List<MeetingModel>> getRecentMeetings() async {
    return _client.get(
      ApiEndpoints.recentMeetings,
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => MeetingModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<List<MeetingModel>> getAllMeetings({int page = 1, int limit = 20}) async {
    return _client.get(
      ApiEndpoints.meetings,
      queryParameters: {'page': page, 'limit': limit},
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => MeetingModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<MeetingModel> createMeeting({required String title, String? description}) async {
    return _client.post(
      ApiEndpoints.meetings,
      data: {'title': title, 'description': description},
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return MeetingModel.fromJson(d);
      },
    );
  }

  Future<MeetingModel> scheduleMeeting({required String title, String? description, required DateTime scheduledAt}) async {
    return _client.post(
      ApiEndpoints.scheduleMeeting,
      data: {'title': title, 'description': description, 'scheduledAt': scheduledAt.toIso8601String()},
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return MeetingModel.fromJson(d);
      },
    );
  }

  Future<MeetingModel> joinByCode({required String code}) async {
    return _client.post(
      ApiEndpoints.joinByCode,
      data: {'code': code},
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return MeetingModel.fromJson(d);
      },
    );
  }
}
