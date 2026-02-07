class SearchResultModel {
  final String id;
  final String type; // meeting, action_item, transcript, user
  final String title;
  final String? subtitle;
  final String? snippet;
  final double? relevance;
  final String? meetingId;
  final DateTime? createdAt;

  const SearchResultModel({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle,
    this.snippet,
    this.relevance,
    this.meetingId,
    this.createdAt,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) => SearchResultModel(
        id: json['id'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String?,
        snippet: json['snippet'] as String?,
        relevance: (json['relevance'] as num?)?.toDouble(),
        meetingId: json['meetingId'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
}
