import '../datasources/ai_remote_datasource.dart';
import '../models/ai_models.dart';

class AiRepository {
  final AiRemoteDatasource _remote;
  AiRepository(this._remote);

  Future<List<TranscriptionEntry>> getTranscription(String meetingId) => _remote.getTranscription(meetingId);
  Future<void> startTranscription(String meetingId) => _remote.startTranscription(meetingId);
  Future<void> stopTranscription(String meetingId) => _remote.stopTranscription(meetingId);
  Future<AiSummary> getSummary(String meetingId) => _remote.getSummary(meetingId);
  Future<AiSummary> generateSummary(String meetingId, {String format = 'executive'}) => _remote.generateSummary(meetingId, format: format);
  Future<List<CopilotMessage>> getCopilotHistory(String meetingId) => _remote.getCopilotHistory(meetingId);
  Future<CopilotMessage> sendCopilotMessage(String meetingId, String message) => _remote.sendCopilotMessage(meetingId, message);
  Future<List<Highlight>> getHighlights(String meetingId) => _remote.getHighlights(meetingId);
  Future<EngagementData> getEngagement(String meetingId) => _remote.getEngagement(meetingId);
}
