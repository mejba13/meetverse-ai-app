import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'notification_provider.dart';

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  return PushNotificationService(ref);
});

class PushNotificationService {
  final Ref _ref;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  PushNotificationService(this._ref);

  static const _channel = AndroidNotificationChannel(
    'meetverse_high',
    'MeetVerse Notifications',
    description: 'Important notifications from MeetVerse AI',
    importance: Importance.high,
  );

  Future<void> initialize() async {
    // Request permission
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Initialize local notifications
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _localNotifications.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create Android notification channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background tap
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Register FCM token
    await _registerToken();

    // Listen for token refresh
    _messaging.onTokenRefresh.listen(_onTokenRefresh);
  }

  Future<void> _registerToken() async {
    final token = await _messaging.getToken();
    if (token != null) {
      try {
        await _ref
            .read(notificationRepositoryProvider)
            .registerDevice(token);
      } catch (_) {}
    }
  }

  /// Public method called after login/register to register FCM token with backend.
  Future<void> registerFcmToken() => _registerToken();

  Future<void> _onTokenRefresh(String token) async {
    try {
      await _ref
          .read(notificationRepositoryProvider)
          .registerDevice(token);
    } catch (_) {}
  }

  Future<void> unregisterToken() async {
    final token = await _messaging.getToken();
    if (token != null) {
      try {
        await _ref
            .read(notificationRepositoryProvider)
            .unregisterDevice(token);
      } catch (_) {}
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data['route'] as String?,
    );

    // Refresh unread count
    _ref.invalidate(unreadNotificationCountProvider);
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    // Navigation handled by GoRouter based on the payload
    _ref.invalidate(unreadNotificationCountProvider);
  }

  void _onNotificationTap(NotificationResponse response) {
    // Navigation handled by GoRouter based on the payload
  }
}
