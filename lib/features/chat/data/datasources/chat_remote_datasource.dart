import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/chat_message_model.dart';

class ChatRemoteDatasource {
  final DioClient _client;
  ChatRemoteDatasource(this._client);

  Future<List<ChatMessageModel>> getMessages(String meetingId) async {
    return _client.get(
      ApiEndpoints.meetingMessages(meetingId),
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<ChatMessageModel> sendMessage(String meetingId, {required String content, String type = 'text'}) async {
    return _client.post(
      ApiEndpoints.sendMessage(meetingId),
      data: {'content': content, 'type': type},
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return ChatMessageModel.fromJson(d);
      },
    );
  }

  Future<void> deleteMessage(String meetingId, String messageId) async {
    await _client.delete(ApiEndpoints.deleteMessage(meetingId, messageId), parser: (_) {});
  }
}
