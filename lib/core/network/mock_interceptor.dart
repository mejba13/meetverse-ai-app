import 'package:dio/dio.dart';

/// Dio interceptor that returns realistic mock data for all API endpoints.
/// Accepts login with admin@meetverse.ai / Admin123!@#456.
class MockInterceptor extends Interceptor {
  static const _demoEmail = 'admin@meetverse.ai';
  static const _demoPassword = 'Admin123!@#456';
  static const _userId = 'usr_001';
  static const _orgId = 'org_001';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.path;
    final method = options.method.toUpperCase();

    // Safely extract data map from request body
    Map<String, dynamic> data;
    if (options.data is Map<String, dynamic>) {
      data = options.data as Map<String, dynamic>;
    } else if (options.data is Map) {
      data = Map<String, dynamic>.from(options.data as Map);
    } else {
      data = <String, dynamic>{};
    }

    final result = _resolve(method, path, data);
    if (result != null) {
      // Check if it's an error response
      if (result.containsKey('_mockError')) {
        return handler.reject(
          DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: result['_mockError'] as int,
              data: {'message': result['_mockMessage']},
            ),
            type: DioExceptionType.badResponse,
            message: result['_mockMessage'] as String?,
          ),
        );
      }
      return handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: result,
        ),
      );
    }

    // Fallback: return empty success for unmatched routes
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: {'data': {}},
      ),
    );
  }

  Map<String, dynamic>? _resolve(String method, String path, Map<String, dynamic> data) {
    // ── Auth ──
    if (path == '/auth/login' && method == 'POST') {
      if (data['email'] == _demoEmail && data['password'] == _demoPassword) {
        return {'data': _authResponse()};
      }
      return _error(401, 'Invalid email or password');
    }
    if (path == '/auth/register' && method == 'POST') {
      return {'data': _authResponse(name: data['name'] as String?)};
    }
    if (path == '/auth/refresh' && method == 'POST') {
      return {'data': _tokens()};
    }
    if (path == '/auth/logout' && method == 'POST') {
      return {'data': null};
    }
    if (path == '/auth/forgot-password' && method == 'POST') {
      return {'data': null};
    }

    // ── Users / Profile ──
    if (path == '/users/me' && method == 'GET') {
      return {'data': _user()};
    }
    if (path == '/users/me' && method == 'PATCH') {
      return {
        'data': _user(
          name: data['name'] as String?,
          email: data['email'] as String?,
        )
      };
    }
    if (path == '/users/me/avatar' && method == 'POST') {
      return {
        'data': {'avatarUrl': 'https://i.pravatar.cc/200?u=$_userId'}
      };
    }
    if (path == '/users/me/preferences' && method == 'PATCH') {
      return {'data': null};
    }
    if (path == '/users/me' && method == 'DELETE') {
      return {'data': null};
    }

    // ── Dashboard ──
    if (path == '/dashboard/stats') {
      return {
        'data': {
          'totalMeetings': 47,
          'hoursInMeetings': 32,
          'actionItemsCompleted': 18,
          'aiInsightsGenerated': 63,
        }
      };
    }

    // ── Meetings ──
    if (path == '/meetings/upcoming') {
      return {'data': _upcomingMeetings()};
    }
    if (path == '/meetings/recent') {
      return {'data': _recentMeetings()};
    }
    if (path == '/meetings' && method == 'GET') {
      return {'data': [..._upcomingMeetings(), ..._recentMeetings()]};
    }
    if (path == '/meetings' && method == 'POST') {
      return {
        'data': _meeting(
          id: 'mtg_new_${DateTime.now().millisecondsSinceEpoch}',
          title: data['title'] as String? ?? 'New Meeting',
          status: 'live',
          startedAt: DateTime.now(),
        ),
      };
    }
    if (path == '/meetings/schedule' && method == 'POST') {
      return {
        'data': _meeting(
          id: 'mtg_sched_${DateTime.now().millisecondsSinceEpoch}',
          title: data['title'] as String? ?? 'Scheduled Meeting',
          status: 'scheduled',
          scheduledAt: data['scheduledAt'] != null
              ? DateTime.tryParse(data['scheduledAt'] as String)
              : DateTime.now().add(const Duration(hours: 1)),
        ),
      };
    }
    if (path == '/meetings/join' && method == 'POST') {
      return {
        'data': _meeting(
          id: 'mtg_join_001',
          title: 'Joined Meeting',
          status: 'live',
          startedAt: DateTime.now().subtract(const Duration(minutes: 10)),
        ),
      };
    }

    // Meeting detail /meetings/:id
    final meetingMatch = RegExp(r'^/meetings/([\w-]+)$').firstMatch(path);
    if (meetingMatch != null && method == 'GET') {
      return {
        'data': _meeting(
          id: meetingMatch.group(1)!,
          title: 'Team Standup',
          status: 'live',
          startedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        ),
      };
    }

    // Meeting join/leave/end
    if (path.contains('/join') || path.contains('/leave') || path.contains('/end')) {
      if (method == 'POST') return {'data': null};
    }

    // LiveKit token
    if (path.contains('/livekit-token')) {
      return {
        'data': {'token': 'mock-livekit-token-${DateTime.now().millisecondsSinceEpoch}'}
      };
    }

    // Recording
    if (path.contains('/recording')) {
      return {'data': {'isRecording': true}};
    }

    // Participants
    if (path.contains('/participants')) {
      return {
        'data': [
          {'id': 'p1', 'userId': _userId, 'name': 'Admin User', 'role': 'host', 'avatarUrl': 'https://i.pravatar.cc/200?u=$_userId', 'joinedAt': DateTime.now().toIso8601String()},
          {'id': 'p2', 'userId': 'usr_002', 'name': 'Sarah Chen', 'role': 'participant', 'avatarUrl': 'https://i.pravatar.cc/200?u=usr_002', 'joinedAt': DateTime.now().toIso8601String()},
          {'id': 'p3', 'userId': 'usr_003', 'name': 'Mike Johnson', 'role': 'participant', 'avatarUrl': 'https://i.pravatar.cc/200?u=usr_003', 'joinedAt': DateTime.now().toIso8601String()},
        ]
      };
    }

    // ── Chat ──
    if (path.contains('/messages') && method == 'GET') {
      return {'data': _chatMessages()};
    }
    if (path.contains('/messages') && method == 'POST') {
      return {
        'data': {
          'id': 'msg_${DateTime.now().millisecondsSinceEpoch}',
          'meetingId': 'mtg_001',
          'userId': _userId,
          'userName': 'Admin User',
          'senderAvatarUrl': 'https://i.pravatar.cc/200?u=$_userId',
          'content': data['content'] ?? '',
          'createdAt': DateTime.now().toIso8601String(),
        }
      };
    }

    // ── AI Features ──
    if (path.contains('/transcription') && !path.contains('/start') && !path.contains('/stop') && !path.contains('/status')) {
      return {'data': _transcription()};
    }
    if (path.contains('/transcription/status')) {
      return {
        'data': {'isActive': true, 'startedAt': DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String()}
      };
    }
    if (path.contains('/transcription/start') || path.contains('/transcription/stop')) {
      return {'data': null};
    }
    if (path.contains('/summary/generate') && method == 'POST') {
      return {'data': _aiSummary()};
    }
    if (path.contains('/summary') && method == 'GET') {
      return {'data': _aiSummary()};
    }
    if (path.contains('/copilot/chat') && method == 'POST') {
      return {
        'data': {
          'id': 'cop_${DateTime.now().millisecondsSinceEpoch}',
          'role': 'assistant',
          'content': 'Based on the meeting discussion, the team agreed to prioritize the mobile app launch for Q2. Key action items include finalizing the API integration and completing the UI review by Friday.',
          'createdAt': DateTime.now().toIso8601String(),
        }
      };
    }
    if (path.contains('/copilot') && method == 'GET') {
      return {
        'data': [
          {'id': 'cop_001', 'role': 'user', 'content': 'What were the key decisions?', 'createdAt': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String()},
          {'id': 'cop_002', 'role': 'assistant', 'content': 'The team made 3 key decisions: 1) Launch mobile app in Q2, 2) Adopt LiveKit for video infrastructure, 3) Use Claude API for AI features.', 'createdAt': DateTime.now().subtract(const Duration(minutes: 4)).toIso8601String()},
        ]
      };
    }
    if (path.contains('/highlights')) {
      return {'data': _highlights()};
    }
    if (path.contains('/engagement')) {
      return {'data': _engagement()};
    }

    // ── Action Items ──
    if (path == '/action-items' && method == 'GET') {
      return {'data': _actionItems()};
    }
    if (path == '/action-items' && method == 'POST') {
      return {
        'data': {
          'id': 'ai_${DateTime.now().millisecondsSinceEpoch}',
          'meetingId': 'mtg_001',
          'title': data['title'] ?? 'New Task',
          'description': data['description'],
          'status': 'pending',
          'priority': data['priority'] ?? 'medium',
          'assigneeName': 'Admin User',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        }
      };
    }
    if (path.startsWith('/action-items/') && method == 'PATCH') {
      return {
        'data': {
          'id': path.split('/').last,
          'meetingId': 'mtg_001',
          'title': data['title'] ?? 'Updated Task',
          'status': data['status'] ?? 'in_progress',
          'priority': data['priority'] ?? 'medium',
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        }
      };
    }
    if (path.contains('/complete') && method == 'POST') {
      return {'data': null};
    }
    if (path.startsWith('/action-items/') && method == 'DELETE') {
      return {'data': null};
    }

    // ── Notifications ──
    if (path == '/notifications' && method == 'GET') {
      return {'data': _notifications()};
    }
    if (path == '/notifications/unread-count') {
      return {
        'data': {'count': 3}
      };
    }
    if (path == '/notifications/mark-all-read') {
      return {'data': null};
    }
    if (path.contains('/notifications/') && path.contains('/read')) {
      return {'data': null};
    }
    if (path == '/notifications/register-device' || path == '/notifications/unregister-device') {
      return {'data': null};
    }

    // ── Organization ──
    if (path == '/organizations' && method == 'GET') {
      return {'data': _organization()};
    }
    if (path.startsWith('/organizations/') && path.endsWith('/members')) {
      return {'data': _orgMembers()};
    }
    if (path.startsWith('/organizations/') && path.endsWith('/settings')) {
      return {'data': {}};
    }
    if (RegExp(r'^/organizations/[\w-]+$').hasMatch(path) && method == 'GET') {
      return {'data': _organization()};
    }

    // ── Search ──
    if (path == '/search') {
      return {'data': _searchResults()};
    }

    return null;
  }

  // ── Data Generators ──

  Map<String, dynamic> _authResponse({String? name}) => {
        'user': _user(name: name),
        'tokens': _tokens(),
      };

  Map<String, dynamic> _tokens() => {
        'accessToken': 'mock_access_${DateTime.now().millisecondsSinceEpoch}',
        'refreshToken': 'mock_refresh_${DateTime.now().millisecondsSinceEpoch}',
      };

  Map<String, dynamic> _user({String? name, String? email}) => {
        'id': _userId,
        'email': email ?? _demoEmail,
        'name': name ?? 'Admin User',
        'avatarUrl': 'https://i.pravatar.cc/200?u=$_userId',
        'organizationId': _orgId,
        'role': 'admin',
        'createdAt': '2024-06-15T10:30:00Z',
        'preferences': {
          'theme': 'dark',
          'timezone': 'America/New_York',
          'notifications': true,
        },
      };

  Map<String, dynamic> _meeting({
    required String id,
    required String title,
    required String status,
    DateTime? scheduledAt,
    DateTime? startedAt,
    DateTime? endedAt,
    int participantCount = 4,
  }) =>
      {
        'id': id,
        'title': title,
        'description': 'Meeting discussion and updates',
        'hostId': _userId,
        'hostName': 'Admin User',
        'status': status,
        'scheduledAt': scheduledAt?.toIso8601String(),
        'startedAt': startedAt?.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'participantCount': participantCount,
        'meetingCode': 'MVS-${id.hashCode.abs() % 10000}',
        'isRecording': status == 'live',
        'hasTranscription': true,
        'organizationId': _orgId,
        'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      };

  List<Map<String, dynamic>> _upcomingMeetings() {
    final now = DateTime.now();
    return [
      _meeting(id: 'mtg_live_001', title: 'Product Sprint Review', status: 'live', startedAt: now.subtract(const Duration(minutes: 22)), participantCount: 6),
      _meeting(id: 'mtg_sched_001', title: 'Design System Workshop', status: 'scheduled', scheduledAt: now.add(const Duration(hours: 2)), participantCount: 0),
      _meeting(id: 'mtg_sched_002', title: 'Client Demo - Acme Corp', status: 'scheduled', scheduledAt: now.add(const Duration(hours: 5)), participantCount: 0),
      _meeting(id: 'mtg_sched_003', title: 'Engineering All-Hands', status: 'scheduled', scheduledAt: now.add(const Duration(days: 1, hours: 3)), participantCount: 0),
    ];
  }

  List<Map<String, dynamic>> _recentMeetings() {
    final now = DateTime.now();
    return [
      _meeting(id: 'mtg_end_001', title: 'API Architecture Review', status: 'ended', startedAt: now.subtract(const Duration(hours: 3)), endedAt: now.subtract(const Duration(hours: 2)), participantCount: 5),
      _meeting(id: 'mtg_end_002', title: 'Weekly Team Standup', status: 'ended', startedAt: now.subtract(const Duration(days: 1, hours: 2)), endedAt: now.subtract(const Duration(days: 1, hours: 1)), participantCount: 8),
      _meeting(id: 'mtg_end_003', title: 'Investor Q&A Prep', status: 'ended', startedAt: now.subtract(const Duration(days: 2)), endedAt: now.subtract(const Duration(days: 2)).add(const Duration(minutes: 45)), participantCount: 3),
      _meeting(id: 'mtg_end_004', title: 'Flutter Migration Planning', status: 'ended', startedAt: now.subtract(const Duration(days: 3)), endedAt: now.subtract(const Duration(days: 3)).add(const Duration(hours: 1)), participantCount: 4),
    ];
  }

  List<Map<String, dynamic>> _chatMessages() {
    final now = DateTime.now();
    return [
      {'id': 'msg_001', 'meetingId': 'mtg_001', 'userId': 'usr_002', 'userName': 'Sarah Chen', 'senderAvatarUrl': 'https://i.pravatar.cc/200?u=usr_002', 'content': 'Can we review the API changes first?', 'createdAt': now.subtract(const Duration(minutes: 15)).toIso8601String()},
      {'id': 'msg_002', 'meetingId': 'mtg_001', 'userId': _userId, 'userName': 'Admin User', 'senderAvatarUrl': 'https://i.pravatar.cc/200?u=$_userId', 'content': 'Sure, let me share my screen.', 'createdAt': now.subtract(const Duration(minutes: 14)).toIso8601String()},
      {'id': 'msg_003', 'meetingId': 'mtg_001', 'userId': 'usr_003', 'userName': 'Mike Johnson', 'senderAvatarUrl': 'https://i.pravatar.cc/200?u=usr_003', 'content': 'The new endpoints look great! I like the pagination approach.', 'createdAt': now.subtract(const Duration(minutes: 10)).toIso8601String()},
      {'id': 'msg_004', 'meetingId': 'mtg_001', 'userId': 'usr_002', 'userName': 'Sarah Chen', 'senderAvatarUrl': 'https://i.pravatar.cc/200?u=usr_002', 'content': 'Agreed. Should we add rate limiting before launch?', 'createdAt': now.subtract(const Duration(minutes: 8)).toIso8601String()},
      {'id': 'msg_005', 'meetingId': 'mtg_001', 'userId': _userId, 'userName': 'Admin User', 'senderAvatarUrl': 'https://i.pravatar.cc/200?u=$_userId', 'content': 'Yes, I\'ll create an action item for that.', 'createdAt': now.subtract(const Duration(minutes: 5)).toIso8601String()},
    ];
  }

  List<Map<String, dynamic>> _transcription() {
    final now = DateTime.now();
    return [
      {'id': 't1', 'speaker': 'Admin User', 'text': 'Welcome everyone. Let\'s start with the sprint review.', 'timestamp': now.subtract(const Duration(minutes: 20)).toIso8601String()},
      {'id': 't2', 'speaker': 'Sarah Chen', 'text': 'I completed the authentication module. All tests are passing.', 'timestamp': now.subtract(const Duration(minutes: 18)).toIso8601String()},
      {'id': 't3', 'speaker': 'Mike Johnson', 'text': 'The dashboard redesign is at 80%. Need one more day for the charts.', 'timestamp': now.subtract(const Duration(minutes: 15)).toIso8601String()},
      {'id': 't4', 'speaker': 'Admin User', 'text': 'Great progress. What about the mobile app integration?', 'timestamp': now.subtract(const Duration(minutes: 12)).toIso8601String()},
      {'id': 't5', 'speaker': 'Sarah Chen', 'text': 'LiveKit integration is done. We just need to test on physical devices.', 'timestamp': now.subtract(const Duration(minutes: 10)).toIso8601String()},
      {'id': 't6', 'speaker': 'Mike Johnson', 'text': 'I can help with iOS testing tomorrow. I have both devices ready.', 'timestamp': now.subtract(const Duration(minutes: 8)).toIso8601String()},
      {'id': 't7', 'speaker': 'Admin User', 'text': 'Perfect. Let\'s aim to wrap up all features by end of week.', 'timestamp': now.subtract(const Duration(minutes: 5)).toIso8601String()},
    ];
  }

  Map<String, dynamic> _aiSummary() => {
        'id': 'sum_001',
        'meetingId': 'mtg_001',
        'format': 'executive',
        'content': '## Sprint Review Summary\n\n'
            '### Key Outcomes\n'
            '- Authentication module completed with full test coverage\n'
            '- Dashboard redesign at 80%, charts pending (ETA: 1 day)\n'
            '- LiveKit mobile integration complete, device testing needed\n\n'
            '### Decisions Made\n'
            '- Mobile app launch target: End of current sprint\n'
            '- iOS testing assigned to Mike Johnson\n'
            '- Rate limiting to be added before production launch\n\n'
            '### Action Items\n'
            '- Complete dashboard charts (Mike - 1 day)\n'
            '- Device testing for LiveKit (Sarah & Mike - tomorrow)\n'
            '- Add API rate limiting (Admin - this week)\n'
            '- Final feature review (All - Friday)',
        'generatedAt': DateTime.now().toIso8601String(),
      };

  List<Map<String, dynamic>> _highlights() {
    final now = DateTime.now();
    return [
      {'id': 'h1', 'type': 'decision', 'content': 'Mobile app launch target set for end of current sprint', 'speaker': 'Admin User', 'timestamp': now.subtract(const Duration(minutes: 12)).toIso8601String()},
      {'id': 'h2', 'type': 'key_moment', 'content': 'Authentication module completed with 100% test coverage', 'speaker': 'Sarah Chen', 'timestamp': now.subtract(const Duration(minutes: 18)).toIso8601String()},
      {'id': 'h3', 'type': 'question', 'content': 'Should we add rate limiting before the production launch?', 'speaker': 'Sarah Chen', 'timestamp': now.subtract(const Duration(minutes: 8)).toIso8601String()},
      {'id': 'h4', 'type': 'topic_change', 'content': 'Discussion moved to mobile app integration status', 'speaker': 'Admin User', 'timestamp': now.subtract(const Duration(minutes: 12)).toIso8601String()},
    ];
  }

  Map<String, dynamic> _engagement() => {
        'overallScore': 85,
        'participationRate': 92,
        'averageSpeakingTime': 4.2,
        'points': [
          {'timestamp': '0:00', 'score': 70},
          {'timestamp': '5:00', 'score': 82},
          {'timestamp': '10:00', 'score': 90},
          {'timestamp': '15:00', 'score': 88},
          {'timestamp': '20:00', 'score': 85},
        ],
      };

  List<Map<String, dynamic>> _actionItems() {
    final now = DateTime.now();
    return [
      {'id': 'ai_001', 'meetingId': 'mtg_end_001', 'title': 'Add API rate limiting', 'description': 'Implement rate limiting middleware for all public endpoints', 'status': 'in_progress', 'priority': 'high', 'assigneeId': _userId, 'assigneeName': 'Admin User', 'dueDate': now.add(const Duration(days: 3)).toIso8601String(), 'createdAt': now.subtract(const Duration(hours: 3)).toIso8601String(), 'updatedAt': now.subtract(const Duration(hours: 1)).toIso8601String()},
      {'id': 'ai_002', 'meetingId': 'mtg_end_001', 'title': 'Complete dashboard charts', 'description': 'Finish fl_chart integration for engagement analytics', 'status': 'pending', 'priority': 'medium', 'assigneeId': 'usr_003', 'assigneeName': 'Mike Johnson', 'dueDate': now.add(const Duration(days: 1)).toIso8601String(), 'createdAt': now.subtract(const Duration(hours: 3)).toIso8601String(), 'updatedAt': now.subtract(const Duration(hours: 3)).toIso8601String()},
      {'id': 'ai_003', 'meetingId': 'mtg_end_001', 'title': 'Test LiveKit on physical devices', 'description': 'Run video call tests on iPhone 15 and Pixel 8', 'status': 'pending', 'priority': 'high', 'assigneeId': 'usr_002', 'assigneeName': 'Sarah Chen', 'dueDate': now.add(const Duration(days: 1)).toIso8601String(), 'createdAt': now.subtract(const Duration(hours: 3)).toIso8601String(), 'updatedAt': now.subtract(const Duration(hours: 3)).toIso8601String()},
      {'id': 'ai_004', 'meetingId': 'mtg_end_002', 'title': 'Update onboarding flow', 'description': 'Simplify the 5-step onboarding to 3 steps', 'status': 'completed', 'priority': 'low', 'assigneeId': _userId, 'assigneeName': 'Admin User', 'dueDate': now.subtract(const Duration(days: 1)).toIso8601String(), 'createdAt': now.subtract(const Duration(days: 5)).toIso8601String(), 'updatedAt': now.subtract(const Duration(days: 1)).toIso8601String()},
      {'id': 'ai_005', 'meetingId': 'mtg_end_003', 'title': 'Prepare investor demo script', 'description': 'Write talking points and demo flow for Series A pitch', 'status': 'urgent', 'priority': 'urgent', 'assigneeId': _userId, 'assigneeName': 'Admin User', 'dueDate': now.subtract(const Duration(hours: 2)).toIso8601String(), 'createdAt': now.subtract(const Duration(days: 2)).toIso8601String(), 'updatedAt': now.subtract(const Duration(days: 2)).toIso8601String()},
      {'id': 'ai_006', 'meetingId': 'mtg_end_002', 'title': 'Review PR #142 - Auth refactor', 'description': 'Code review and approve the authentication refactoring PR', 'status': 'pending', 'priority': 'medium', 'assigneeId': 'usr_003', 'assigneeName': 'Mike Johnson', 'dueDate': now.add(const Duration(days: 2)).toIso8601String(), 'createdAt': now.subtract(const Duration(days: 1)).toIso8601String(), 'updatedAt': now.subtract(const Duration(days: 1)).toIso8601String()},
    ];
  }

  List<Map<String, dynamic>> _notifications() {
    final now = DateTime.now();
    return [
      {'id': 'n1', 'type': 'meeting_starting', 'title': 'Meeting Starting', 'body': 'Product Sprint Review starts now', 'isRead': false, 'meetingId': 'mtg_live_001', 'createdAt': now.subtract(const Duration(minutes: 22)).toIso8601String()},
      {'id': 'n2', 'type': 'ai_summary', 'title': 'AI Summary Ready', 'body': 'Summary for "API Architecture Review" is ready', 'isRead': false, 'meetingId': 'mtg_end_001', 'createdAt': now.subtract(const Duration(hours: 2)).toIso8601String()},
      {'id': 'n3', 'type': 'action_item', 'title': 'Action Item Due', 'body': 'Prepare investor demo script is overdue', 'isRead': false, 'actionItemId': 'ai_005', 'createdAt': now.subtract(const Duration(hours: 3)).toIso8601String()},
      {'id': 'n4', 'type': 'meeting_invite', 'title': 'Meeting Invitation', 'body': 'You\'re invited to Design System Workshop', 'isRead': true, 'meetingId': 'mtg_sched_001', 'createdAt': now.subtract(const Duration(hours: 5)).toIso8601String()},
      {'id': 'n5', 'type': 'system', 'title': 'Welcome to MeetVerse AI', 'body': 'Your account is set up. Start your first AI-powered meeting!', 'isRead': true, 'createdAt': now.subtract(const Duration(days: 7)).toIso8601String()},
    ];
  }

  Map<String, dynamic> _organization() => {
        'id': _orgId,
        'name': 'MeetVerse Inc.',
        'logoUrl': 'https://i.pravatar.cc/200?u=$_orgId',
        'memberCount': 12,
        'plan': 'pro',
        'createdAt': '2024-01-10T08:00:00Z',
      };

  List<Map<String, dynamic>> _orgMembers() => [
        {'id': _userId, 'name': 'Admin User', 'email': _demoEmail, 'role': 'admin', 'avatarUrl': 'https://i.pravatar.cc/200?u=$_userId', 'joinedAt': '2024-01-10T08:00:00Z'},
        {'id': 'usr_002', 'name': 'Sarah Chen', 'email': 'sarah@meetverse.ai', 'role': 'member', 'avatarUrl': 'https://i.pravatar.cc/200?u=usr_002', 'joinedAt': '2024-02-15T10:00:00Z'},
        {'id': 'usr_003', 'name': 'Mike Johnson', 'email': 'mike@meetverse.ai', 'role': 'member', 'avatarUrl': 'https://i.pravatar.cc/200?u=usr_003', 'joinedAt': '2024-03-01T09:00:00Z'},
        {'id': 'usr_004', 'name': 'Emily Davis', 'email': 'emily@meetverse.ai', 'role': 'member', 'avatarUrl': 'https://i.pravatar.cc/200?u=usr_004', 'joinedAt': '2024-03-20T14:00:00Z'},
        {'id': 'usr_005', 'name': 'Alex Rivera', 'email': 'alex@meetverse.ai', 'role': 'member', 'avatarUrl': 'https://i.pravatar.cc/200?u=usr_005', 'joinedAt': '2024-04-05T11:00:00Z'},
      ];

  List<Map<String, dynamic>> _searchResults() => [
        {'id': 's1', 'type': 'meeting', 'title': 'Product Sprint Review', 'subtitle': 'Live now - 6 participants', 'snippet': 'Discussion about mobile app launch timeline', 'relevance': 0.95},
        {'id': 's2', 'type': 'transcript', 'title': 'API Architecture Review', 'subtitle': 'Transcription - 2 hours ago', 'snippet': '...rate limiting should be implemented before production launch...', 'relevance': 0.87},
        {'id': 's3', 'type': 'action', 'title': 'Add API rate limiting', 'subtitle': 'Action Item - High priority', 'snippet': 'Implement rate limiting middleware for all public endpoints', 'relevance': 0.82},
      ];

  Map<String, dynamic> _error(int code, String message) => {
        '_mockError': code,
        '_mockMessage': message,
      };
}
