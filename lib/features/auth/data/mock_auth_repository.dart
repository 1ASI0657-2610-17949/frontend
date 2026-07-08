import '../models/authenticated_user.dart';
import '../models/user_role.dart';
import 'auth_repository.dart';

/// Placeholder implementation with no real network call: simulates
/// latency and always succeeds (client-side validation already gated
/// obviously-bad input before this is invoked). Used by widget tests so
/// they don't depend on a running backend; the real app wires
/// [HttpAuthRepository] instead (see `main.dart`).
///
/// The real backend decides `role` server-side and never receives it from
/// the client, so this mock has no such input either — it infers a role
/// from the identifier text (containing "ong" -> ROLE_ONG) purely so
/// manual/offline testing can reach both role-specific home screens.
class MockAuthRepository implements AuthRepository {
  @override
  Future<AuthenticatedUser> signIn({
    required String identifier,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    return AuthenticatedUser(
      id: DateTime.now().millisecondsSinceEpoch,
      username: identifier,
      token: 'mock-jwt-${DateTime.now().millisecondsSinceEpoch}',
      role: identifier.toLowerCase().contains('ong')
          ? UserRole.ong
          : UserRole.donor,
    );
  }

  @override
  Future<AuthenticatedUser> signUp({
    required String username,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    return AuthenticatedUser(
      id: DateTime.now().millisecondsSinceEpoch,
      username: username,
      token: 'mock-jwt-${DateTime.now().millisecondsSinceEpoch}',
      role: role,
    );
  }
}
