import 'user_role.dart';

/// Mirrors the real backend's `AuthenticatedUserResource` response shape
/// for a successful sign-in: `{ id, username, token, role }`.
class AuthenticatedUser {
  const AuthenticatedUser({
    required this.id,
    required this.username,
    required this.token,
    required this.role,
  });

  final int id;
  final String username;
  final String token;
  final UserRole role;

  factory AuthenticatedUser.fromJson(Map<String, dynamic> json) {
    return AuthenticatedUser(
      id: json['id'] as int,
      username: json['username'] as String,
      token: json['token'] as String,
      role: UserRole.fromApiValue(json['role'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'token': token,
    'role': role.apiValue,
  };
}
