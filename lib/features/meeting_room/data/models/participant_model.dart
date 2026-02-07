class ParticipantModel {
  final String id;
  final String userId;
  final String name;
  final String? avatarUrl;
  final bool isMuted;
  final bool isCameraOff;
  final bool isScreenSharing;
  final bool isSpeaking;
  final bool isHost;
  final DateTime joinedAt;

  const ParticipantModel({
    required this.id,
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.isMuted = false,
    this.isCameraOff = false,
    this.isScreenSharing = false,
    this.isSpeaking = false,
    this.isHost = false,
    required this.joinedAt,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) => ParticipantModel(
    id: json['id'] as String,
    userId: json['userId'] as String,
    name: json['name'] as String,
    avatarUrl: json['avatarUrl'] as String?,
    isMuted: json['isMuted'] as bool? ?? false,
    isCameraOff: json['isCameraOff'] as bool? ?? false,
    isScreenSharing: json['isScreenSharing'] as bool? ?? false,
    isSpeaking: json['isSpeaking'] as bool? ?? false,
    isHost: json['isHost'] as bool? ?? false,
    joinedAt: DateTime.parse(json['joinedAt'] as String),
  );
}
