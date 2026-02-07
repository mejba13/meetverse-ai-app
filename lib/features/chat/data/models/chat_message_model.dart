class ChatMessageModel {
  final String id;
  final String meetingId;
  final String senderId;
  final String senderName;
  final String? senderAvatarUrl;
  final String content;
  final String type; // text, file, image
  final String? fileUrl;
  final String? fileName;
  final List<String> reactions;
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.meetingId,
    required this.senderId,
    required this.senderName,
    this.senderAvatarUrl,
    required this.content,
    this.type = 'text',
    this.fileUrl,
    this.fileName,
    this.reactions = const [],
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) => ChatMessageModel(
    id: json['id'] as String,
    meetingId: json['meetingId'] as String,
    senderId: json['senderId'] as String,
    senderName: json['senderName'] as String,
    senderAvatarUrl: json['senderAvatarUrl'] as String?,
    content: json['content'] as String,
    type: json['type'] as String? ?? 'text',
    fileUrl: json['fileUrl'] as String?,
    fileName: json['fileName'] as String?,
    reactions: (json['reactions'] as List?)?.cast<String>() ?? [],
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
