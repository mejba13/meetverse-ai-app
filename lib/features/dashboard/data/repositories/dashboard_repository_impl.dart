import '../datasources/dashboard_remote_datasource.dart';
import '../models/meeting_model.dart';

class DashboardRepository {
  final DashboardRemoteDatasource _remoteDatasource;

  DashboardRepository(this._remoteDatasource);

  Future<DashboardStats> getStats() => _remoteDatasource.getStats();
  Future<List<MeetingModel>> getUpcomingMeetings() => _remoteDatasource.getUpcomingMeetings();
  Future<List<MeetingModel>> getRecentMeetings() => _remoteDatasource.getRecentMeetings();
  Future<List<MeetingModel>> getAllMeetings({int page = 1}) => _remoteDatasource.getAllMeetings(page: page);
  Future<MeetingModel> createMeeting({required String title, String? description}) =>
      _remoteDatasource.createMeeting(title: title, description: description);
  Future<MeetingModel> scheduleMeeting({required String title, String? description, required DateTime scheduledAt}) =>
      _remoteDatasource.scheduleMeeting(title: title, description: description, scheduledAt: scheduledAt);
  Future<MeetingModel> joinByCode({required String code}) => _remoteDatasource.joinByCode(code: code);
}
