import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/notification_model.dart';

class NotificationRemoteDatasource {
  final DioClient _client;
  NotificationRemoteDatasource(this._client);

  Future<List<NotificationModel>> getAll() async {
    return _client.get(
      ApiEndpoints.notifications,
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<void> markAsRead(String id) async {
    await _client.post(ApiEndpoints.markRead(id), parser: (_) {});
  }

  Future<void> markAllRead() async {
    await _client.post(ApiEndpoints.markAllRead, parser: (_) {});
  }

  Future<int> getUnreadCount() async {
    return _client.get(
      ApiEndpoints.unreadCount,
      parser: (data) {
        if (data is Map<String, dynamic> && data['data'] is Map) {
          return (data['data'] as Map)['count'] as int? ?? 0;
        }
        return 0;
      },
    );
  }

  Future<void> registerDevice(String token) async {
    await _client.post(
      ApiEndpoints.registerDevice,
      data: {'token': token, 'platform': 'fcm'},
      parser: (_) {},
    );
  }

  Future<void> unregisterDevice(String token) async {
    await _client.post(
      ApiEndpoints.unregisterDevice,
      data: {'token': token},
      parser: (_) {},
    );
  }
}
