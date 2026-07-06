import '../models/authenticated_user.dart';
import '../models/user_role.dart';

/// Abstraction over the sign-in operation, so [MockAuthRepository]
/// (used today) and a future `HttpAuthRepository` (calling the real
/// `POST /api/v1/auth/sign-in`) are interchangeable behind
/// `AuthController`.
///
/// Note: the real backend's sign-in request only carries
/// `identifier`/`password` — the role is decided by the server and
/// returned in the response, never sent by the client. [selectedRole]
/// exists here only because this mock has no server to tell it the
/// role; the UI collects it via a dropdown instead. When
/// `HttpAuthRepository` is written, it will ignore [selectedRole] when
/// building the request body and read `role` from the response instead.
abstract class AuthRepository {
  Future<AuthenticatedUser> signIn({
    required String identifier,
    required String password,
    required UserRole selectedRole,
  });
}
