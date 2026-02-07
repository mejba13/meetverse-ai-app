class NotificationModel {
  final String id;
  final String type; // meeting_invite, meeting_starting, action_item, ai_summary, system
  final String title;
  final String body;
  final bool isRead;
  final String? meetingId;
  final String? actionItemId;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.isRead = false,
    this.meetingId,
    this.actionItemId,
    this.metadata,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
    id: json['id'] as String,
    type: json['type'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    isRead: json['isRead'] as bool? ?? false,
    meetingId: json['meetingId'] as String?,
    actionItemId: json['actionItemId'] as String?,
    metadata: json['metadata'] as Map<String, dynamic>?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
