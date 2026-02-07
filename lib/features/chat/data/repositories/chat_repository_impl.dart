import '../datasources/chat_remote_datasource.dart';
import '../models/chat_message_model.dart';

class ChatRepository {
  final ChatRemoteDatasource _remote;
  ChatRepository(this._remote);

  Future<List<ChatMessageModel>> getMessages(String meetingId) => _remote.getMessages(meetingId);
  Future<ChatMessageModel> sendMessage(String meetingId, {required String content, String type = 'text'}) =>
      _remote.sendMessage(meetingId, content: content, type: type);
  Future<void> deleteMessage(String meetingId, String messageId) => _remote.deleteMessage(meetingId, messageId);
}
