import '../../domain/entities/user_entity.dart';

/// User data model — extends entity with JSON serialization
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    super.avatarUrl,
    super.createdAt,
  });

  /// From Supabase profiles table row
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: (json['email'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  /// From Supabase auth.User object fields
  factory UserModel.fromSupabaseUser({
    required String id,
    required String? email,
    String? fullName,
    String? avatarUrl,
  }) {
    return UserModel(
      id: id,
      email: email ?? '',
      fullName: fullName ?? '',
      avatarUrl: avatarUrl,
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
