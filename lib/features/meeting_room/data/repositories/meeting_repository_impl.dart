import '../datasources/meeting_remote_datasource.dart';
import '../../../dashboard/data/models/meeting_model.dart';
import '../models/participant_model.dart';

class MeetingRepository {
  final MeetingRemoteDatasource _remote;
  MeetingRepository(this._remote);

  Future<MeetingModel> getMeeting(String id) => _remote.getMeeting(id);
  Future<String> getLivekitToken(String meetingId) => _remote.getLivekitToken(meetingId);
  Future<MeetingModel> joinMeeting(String id) => _remote.joinMeeting(id);
  Future<void> leaveMeeting(String id) => _remote.leaveMeeting(id);
  Future<void> endMeeting(String id) => _remote.endMeeting(id);
  Future<List<ParticipantModel>> getParticipants(String meetingId) => _remote.getParticipants(meetingId);
  Future<void> startRecording(String meetingId) => _remote.startRecording(meetingId);
  Future<void> stopRecording(String meetingId) => _remote.stopRecording(meetingId);
}
