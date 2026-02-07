class UserModel {
  final String id;
  final String email;
  final String name;
  final String? avatarUrl;
  final String? organizationId;
  final String role;
  final DateTime createdAt;
  final Map<String, dynamic>? preferences;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.organizationId,
    this.role = 'member',
    required this.createdAt,
    this.preferences,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    email: json['email'] as String,
    name: json['name'] as String,
    avatarUrl: json['avatarUrl'] as String?,
    organizationId: json['organizationId'] as String?,
    role: json['role'] as String? ?? 'member',
    createdAt: DateTime.parse(json['createdAt'] as String),
    preferences: json['preferences'] as Map<String, dynamic>?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'avatarUrl': avatarUrl,
    'organizationId': organizationId,
    'role': role,
    'createdAt': createdAt.toIso8601String(),
    'preferences': preferences,
  };

  UserModel copyWith({
    String? name,
    String? avatarUrl,
    String? organizationId,
    String? role,
    Map<String, dynamic>? preferences,
  }) => UserModel(
    id: id,
    email: email,
    name: name ?? this.name,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    organizationId: organizationId ?? this.organizationId,
    role: role ?? this.role,
    createdAt: createdAt,
    preferences: preferences ?? this.preferences,
  );
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;

  const AuthTokens({required this.accessToken, required this.refreshToken});

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );
}

class AuthResponse {
  final UserModel user;
  final AuthTokens tokens;

  const AuthResponse({required this.user, required this.tokens});

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    tokens: AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
  );
}
