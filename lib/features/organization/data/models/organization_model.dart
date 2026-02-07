class OrganizationModel {
  final String id;
  final String name;
  final String? logoUrl;
  final int memberCount;
  final String plan; // free, pro, enterprise
  final DateTime createdAt;

  const OrganizationModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.memberCount = 0,
    this.plan = 'free',
    required this.createdAt,
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) => OrganizationModel(
    id: json['id'] as String,
    name: json['name'] as String,
    logoUrl: json['logoUrl'] as String?,
    memberCount: json['memberCount'] as int? ?? 0,
    plan: json['plan'] as String? ?? 'free',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class OrgMember {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String role;
  final DateTime joinedAt;

  const OrgMember({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.role = 'member',
    required this.joinedAt,
  });

  factory OrgMember.fromJson(Map<String, dynamic> json) => OrgMember(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    avatarUrl: json['avatarUrl'] as String?,
    role: json['role'] as String? ?? 'member',
    joinedAt: DateTime.parse(json['joinedAt'] as String),
  );
}
