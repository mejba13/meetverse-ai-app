import '../datasources/notification_remote_datasource.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final NotificationRemoteDatasource _remote;
  NotificationRepository(this._remote);

  Future<List<NotificationModel>> getAll() => _remote.getAll();
  Future<void> markAsRead(String id) => _remote.markAsRead(id);
  Future<void> markAllRead() => _remote.markAllRead();
  Future<int> getUnreadCount() => _remote.getUnreadCount();
  Future<void> registerDevice(String token) => _remote.registerDevice(token);
  Future<void> unregisterDevice(String token) => _remote.unregisterDevice(token);
}
