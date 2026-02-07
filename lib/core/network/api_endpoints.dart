abstract final class ApiEndpoints {
  static const String baseUrl = 'https://api.meetverse.ai/api/v1';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String googleAuth = '/auth/google';
  static const String githubAuth = '/auth/github';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String verifyEmail = '/auth/verify-email';

  // Users
  static const String me = '/users/me';
  static const String updateProfile = '/users/me';
  static const String uploadAvatar = '/users/me/avatar';
  static const String updatePreferences = '/users/me/preferences';
  static const String deleteAccount = '/users/me';

  // Meetings
  static const String meetings = '/meetings';
  static String meeting(String id) => '/meetings/$id';
  static String joinMeeting(String id) => '/meetings/$id/join';
  static String leaveMeeting(String id) => '/meetings/$id/leave';
  static String endMeeting(String id) => '/meetings/$id/end';
  static String meetingParticipants(String id) => '/meetings/$id/participants';
  static String meetingRecording(String id) => '/meetings/$id/recording';
  static String startRecording(String id) => '/meetings/$id/recording/start';
  static String stopRecording(String id) => '/meetings/$id/recording/stop';
  static const String joinByCode = '/meetings/join';
  static const String scheduleMeeting = '/meetings/schedule';
  static const String upcomingMeetings = '/meetings/upcoming';
  static const String recentMeetings = '/meetings/recent';

  // LiveKit
  static String livekitToken(String meetingId) =>
      '/meetings/$meetingId/livekit-token';

  // Chat
  static String meetingMessages(String meetingId) =>
      '/meetings/$meetingId/messages';
  static String sendMessage(String meetingId) =>
      '/meetings/$meetingId/messages';
  static String deleteMessage(String meetingId, String msgId) =>
      '/meetings/$meetingId/messages/$msgId';

  // AI Features
  static String transcription(String meetingId) =>
      '/meetings/$meetingId/transcription';
  static String transcriptionStatus(String meetingId) =>
      '/meetings/$meetingId/transcription/status';
  static String startTranscription(String meetingId) =>
      '/meetings/$meetingId/transcription/start';
  static String stopTranscription(String meetingId) =>
      '/meetings/$meetingId/transcription/stop';
  static String summary(String meetingId) => '/meetings/$meetingId/summary';
  static String generateSummary(String meetingId) =>
      '/meetings/$meetingId/summary/generate';
  static String copilot(String meetingId) => '/meetings/$meetingId/copilot';
  static String copilotChat(String meetingId) =>
      '/meetings/$meetingId/copilot/chat';
  static String highlights(String meetingId) =>
      '/meetings/$meetingId/highlights';
  static String engagement(String meetingId) =>
      '/meetings/$meetingId/engagement';

  // Action Items
  static const String actionItems = '/action-items';
  static String actionItem(String id) => '/action-items/$id';
  static String completeActionItem(String id) => '/action-items/$id/complete';
  static String meetingActionItems(String meetingId) =>
      '/meetings/$meetingId/action-items';

  // Notifications
  static const String notifications = '/notifications';
  static String notification(String id) => '/notifications/$id';
  static const String markAllRead = '/notifications/mark-all-read';
  static String markRead(String id) => '/notifications/$id/read';
  static const String registerDevice = '/notifications/register-device';
  static const String unregisterDevice = '/notifications/unregister-device';
  static const String unreadCount = '/notifications/unread-count';

  // Organization
  static const String organizations = '/organizations';
  static String organization(String id) => '/organizations/$id';
  static String orgMembers(String id) => '/organizations/$id/members';
  static String orgSettings(String id) => '/organizations/$id/settings';

  // Search
  static const String search = '/search';

  // Dashboard
  static const String dashboardStats = '/dashboard/stats';
}
