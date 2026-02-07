import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../dashboard/data/models/meeting_model.dart';
import '../models/participant_model.dart';

class MeetingRemoteDatasource {
  final DioClient _client;

  MeetingRemoteDatasource(this._client);

  Future<MeetingModel> getMeeting(String id) async {
    return _client.get(
      ApiEndpoints.meeting(id),
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return MeetingModel.fromJson(d);
      },
    );
  }

  Future<String> getLivekitToken(String meetingId) async {
    return _client.get(
      ApiEndpoints.livekitToken(meetingId),
      parser: (data) {
        if (data is Map<String, dynamic> && data['data'] is Map) {
          return (data['data'] as Map)['token'] as String? ?? '';
        }
        return '';
      },
    );
  }

  Future<MeetingModel> joinMeeting(String id) async {
    return _client.post(
      ApiEndpoints.joinMeeting(id),
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return MeetingModel.fromJson(d);
      },
    );
  }

  Future<void> leaveMeeting(String id) async {
    await _client.post(ApiEndpoints.leaveMeeting(id), parser: (_) {});
  }

  Future<void> endMeeting(String id) async {
    await _client.post(ApiEndpoints.endMeeting(id), parser: (_) {});
  }

  Future<List<ParticipantModel>> getParticipants(String meetingId) async {
    return _client.get(
      ApiEndpoints.meetingParticipants(meetingId),
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => ParticipantModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<void> startRecording(String meetingId) async {
    await _client.post(ApiEndpoints.startRecording(meetingId), parser: (_) {});
  }

  Future<void> stopRecording(String meetingId) async {
    await _client.post(ApiEndpoints.stopRecording(meetingId), parser: (_) {});
  }
}
