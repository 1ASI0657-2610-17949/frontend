import 'user_role.dart';

/// Mirrors the backend's `POST /api/v1/auth/sign-up` request body
/// (`SignUpResource`). Unlike sign-in, the client DOES send the chosen
/// `role` here (only `ROLE_DONOR` / `ROLE_ONG` are user-selectable).
class SignUpRequest {
  const SignUpRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.role,
  });

  /// Required, 7–50 chars.
  final String username;

  /// Required, valid email.
  final String email;

  /// Required, 8–120 chars.
  final String password;

  /// Donor or ONG (admin is not user-selectable).
  final UserRole role;

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'password': password,
        'role': role.apiValue,
      };
}
