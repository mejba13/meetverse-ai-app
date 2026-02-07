abstract final class RouteNames {
  // Auth
  static const login = '/login';
  static const register = '/register';
  static const biometric = '/biometric';

  // Main tabs
  static const dashboard = '/dashboard';
  static const actionItems = '/action-items';
  static const notifications = '/notifications';
  static const profile = '/profile';

  // Meeting
  static const preJoin = '/meeting/:id/pre-join';
  static const meetingRoom = '/meeting/:id/room';
  static const meetingChat = '/meeting/:id/chat';
  static const aiSummary = '/meeting/:id/summary';

  // Other
  static const search = '/search';

  // Helpers
  static String preJoinPath(String id) => '/meeting/$id/pre-join';
  static String meetingRoomPath(String id) => '/meeting/$id/room';
  static String meetingChatPath(String id) => '/meeting/$id/chat';
  static String aiSummaryPath(String id) => '/meeting/$id/summary';
}
