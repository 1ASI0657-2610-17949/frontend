import '../models/authenticated_user.dart';
import '../models/user_role.dart';

/// Abstraction over auth operations, so [MockAuthRepository] and
/// [HttpAuthRepository] (calling the real auth endpoints through the
/// gateway) are interchangeable behind `AuthController`.
///
/// Sign-in matches the real backend's contract exactly: the request only
/// carries `identifier`/`password` — the role is decided by the server and
/// comes back on [AuthenticatedUser.role].
abstract class AuthRepository {
  Future<AuthenticatedUser> signIn({
    required String identifier,
    required String password,
  });

  /// Registers a new account then signs it in, returning the authenticated
  /// user. The backend's `sign-up` does NOT return a token, so
  /// implementations chain a `sign-in` afterwards.
  Future<AuthenticatedUser> signUp({
    required String username,
    required String email,
    required String password,
    required UserRole role,
  });
}
