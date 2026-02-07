class ActionItemModel {
  final String id;
  final String meetingId;
  final String title;
  final String? description;
  final String status; // pending, in_progress, completed
  final String priority; // low, medium, high, urgent
  final String? assigneeId;
  final String? assigneeName;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ActionItemModel({
    required this.id,
    required this.meetingId,
    required this.title,
    this.description,
    this.status = 'pending',
    this.priority = 'medium',
    this.assigneeId,
    this.assigneeName,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ActionItemModel.fromJson(Map<String, dynamic> json) => ActionItemModel(
    id: json['id'] as String,
    meetingId: json['meetingId'] as String,
    title: json['title'] as String,
    description: json['description'] as String?,
    status: json['status'] as String? ?? 'pending',
    priority: json['priority'] as String? ?? 'medium',
    assigneeId: json['assigneeId'] as String?,
    assigneeName: json['assigneeName'] as String?,
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'status': status,
    'priority': priority,
    'assigneeId': assigneeId,
    'dueDate': dueDate?.toIso8601String(),
  };

  bool get isCompleted => status == 'completed';
  bool get isOverdue => dueDate != null && dueDate!.isBefore(DateTime.now()) && !isCompleted;
}
