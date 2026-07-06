/// Mirrors the real backend's `POST /api/v1/auth/sign-in` request body.
/// Not used by the mock repository's logic, but documents the exact
/// wire contract for the future `HttpAuthRepository`.
class SignInRequest {
  const SignInRequest({required this.identifier, required this.password});

  /// Username or email. Required, max 100 chars.
  final String identifier;

  /// Required, 8-120 chars.
  final String password;

  Map<String, dynamic> toJson() => {
    'identifier': identifier,
    'password': password,
  };
}
