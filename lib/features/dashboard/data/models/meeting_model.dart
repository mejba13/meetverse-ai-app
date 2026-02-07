class MeetingModel {
  final String id;
  final String title;
  final String? description;
  final String hostId;
  final String? hostName;
  final String status; // scheduled, live, ended, cancelled
  final DateTime? scheduledAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int participantCount;
  final String? meetingCode;
  final bool isRecording;
  final bool hasTranscription;
  final String? organizationId;
  final DateTime createdAt;

  const MeetingModel({
    required this.id,
    required this.title,
    this.description,
    required this.hostId,
    this.hostName,
    required this.status,
    this.scheduledAt,
    this.startedAt,
    this.endedAt,
    this.participantCount = 0,
    this.meetingCode,
    this.isRecording = false,
    this.hasTranscription = false,
    this.organizationId,
    required this.createdAt,
  });

  factory MeetingModel.fromJson(Map<String, dynamic> json) => MeetingModel(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    hostId: json['hostId'] as String,
    hostName: json['hostName'] as String?,
    status: json['status'] as String,
    scheduledAt: json['scheduledAt'] != null ? DateTime.parse(json['scheduledAt'] as String) : null,
    startedAt: json['startedAt'] != null ? DateTime.parse(json['startedAt'] as String) : null,
    endedAt: json['endedAt'] != null ? DateTime.parse(json['endedAt'] as String) : null,
    participantCount: json['participantCount'] as int? ?? 0,
    meetingCode: json['meetingCode'] as String?,
    isRecording: json['isRecording'] as bool? ?? false,
    hasTranscription: json['hasTranscription'] as bool? ?? false,
    organizationId: json['organizationId'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'hostId': hostId,
    'status': status,
    'scheduledAt': scheduledAt?.toIso8601String(),
    'meetingCode': meetingCode,
  };

  bool get isLive => status == 'live';
  bool get isScheduled => status == 'scheduled';
  bool get isEnded => status == 'ended';

  Duration? get duration {
    if (startedAt == null) return null;
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt!);
  }
}

class DashboardStats {
  final int totalMeetings;
  final int hoursInMeetings;
  final int actionItemsCompleted;
  final int aiInsightsGenerated;

  const DashboardStats({
    this.totalMeetings = 0,
    this.hoursInMeetings = 0,
    this.actionItemsCompleted = 0,
    this.aiInsightsGenerated = 0,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
    totalMeetings: json['totalMeetings'] as int? ?? 0,
    hoursInMeetings: json['hoursInMeetings'] as int? ?? 0,
    actionItemsCompleted: json['actionItemsCompleted'] as int? ?? 0,
    aiInsightsGenerated: json['aiInsightsGenerated'] as int? ?? 0,
  );
}
