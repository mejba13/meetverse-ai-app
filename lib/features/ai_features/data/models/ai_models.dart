class TranscriptionEntry {
  final String id;
  final String speaker;
  final String text;
  final DateTime timestamp;
  final double confidence;

  const TranscriptionEntry({
    required this.id,
    required this.speaker,
    required this.text,
    required this.timestamp,
    this.confidence = 1.0,
  });

  factory TranscriptionEntry.fromJson(Map<String, dynamic> json) => TranscriptionEntry(
    id: json['id'] as String,
    speaker: json['speaker'] as String,
    text: json['text'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
    confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
  );
}

class AiSummary {
  final String id;
  final String meetingId;
  final String format; // executive, detailed, action_focused
  final String content;
  final List<String> keyPoints;
  final List<String> decisions;
  final DateTime generatedAt;

  const AiSummary({
    required this.id,
    required this.meetingId,
    required this.format,
    required this.content,
    this.keyPoints = const [],
    this.decisions = const [],
    required this.generatedAt,
  });

  factory AiSummary.fromJson(Map<String, dynamic> json) => AiSummary(
    id: json['id'] as String,
    meetingId: json['meetingId'] as String,
    format: json['format'] as String? ?? 'executive',
    content: json['content'] as String,
    keyPoints: (json['keyPoints'] as List?)?.cast<String>() ?? [],
    decisions: (json['decisions'] as List?)?.cast<String>() ?? [],
    generatedAt: DateTime.parse(json['generatedAt'] as String),
  );
}

class CopilotMessage {
  final String id;
  final String role; // user, assistant
  final String content;
  final DateTime timestamp;

  const CopilotMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  factory CopilotMessage.fromJson(Map<String, dynamic> json) => CopilotMessage(
    id: json['id'] as String,
    role: json['role'] as String,
    content: json['content'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}

class Highlight {
  final String id;
  final String type; // decision, key_moment, quote, question, topic_change
  final String content;
  final String? speaker;
  final DateTime timestamp;

  const Highlight({
    required this.id,
    required this.type,
    required this.content,
    this.speaker,
    required this.timestamp,
  });

  factory Highlight.fromJson(Map<String, dynamic> json) => Highlight(
    id: json['id'] as String,
    type: json['type'] as String,
    content: json['content'] as String,
    speaker: json['speaker'] as String?,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}

class EngagementData {
  final double overallScore;
  final Map<String, double> speakerBreakdown;
  final List<EngagementPoint> timeline;

  const EngagementData({
    required this.overallScore,
    this.speakerBreakdown = const {},
    this.timeline = const [],
  });

  factory EngagementData.fromJson(Map<String, dynamic> json) => EngagementData(
    overallScore: (json['overallScore'] as num).toDouble(),
    speakerBreakdown: (json['speakerBreakdown'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, (v as num).toDouble())) ?? {},
    timeline: (json['timeline'] as List?)?.map((e) => EngagementPoint.fromJson(e as Map<String, dynamic>)).toList() ?? [],
  );
}

class EngagementPoint {
  final DateTime time;
  final double score;

  const EngagementPoint({required this.time, required this.score});

  factory EngagementPoint.fromJson(Map<String, dynamic> json) => EngagementPoint(
    time: DateTime.parse(json['time'] as String),
    score: (json['score'] as num).toDouble(),
  );
}
