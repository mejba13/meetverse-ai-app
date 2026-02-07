import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/ai_models.dart';

class AiRemoteDatasource {
  final DioClient _client;
  AiRemoteDatasource(this._client);

  Future<List<TranscriptionEntry>> getTranscription(String meetingId) async {
    return _client.get(
      ApiEndpoints.transcription(meetingId),
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => TranscriptionEntry.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<void> startTranscription(String meetingId) async {
    await _client.post(ApiEndpoints.startTranscription(meetingId), parser: (_) {});
  }

  Future<void> stopTranscription(String meetingId) async {
    await _client.post(ApiEndpoints.stopTranscription(meetingId), parser: (_) {});
  }

  Future<AiSummary> getSummary(String meetingId) async {
    return _client.get(
      ApiEndpoints.summary(meetingId),
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return AiSummary.fromJson(d);
      },
    );
  }

  Future<AiSummary> generateSummary(String meetingId, {String format = 'executive'}) async {
    return _client.post(
      ApiEndpoints.generateSummary(meetingId),
      data: {'format': format},
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return AiSummary.fromJson(d);
      },
    );
  }

  Future<List<CopilotMessage>> getCopilotHistory(String meetingId) async {
    return _client.get(
      ApiEndpoints.copilot(meetingId),
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => CopilotMessage.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<CopilotMessage> sendCopilotMessage(String meetingId, String message) async {
    return _client.post(
      ApiEndpoints.copilotChat(meetingId),
      data: {'message': message},
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return CopilotMessage.fromJson(d);
      },
    );
  }

  Future<List<Highlight>> getHighlights(String meetingId) async {
    return _client.get(
      ApiEndpoints.highlights(meetingId),
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => Highlight.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<EngagementData> getEngagement(String meetingId) async {
    return _client.get(
      ApiEndpoints.engagement(meetingId),
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return EngagementData.fromJson(d);
      },
    );
  }
}
