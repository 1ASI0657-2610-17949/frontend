import '../models/authenticated_user.dart';
import '../models/user_role.dart';
import 'auth_repository.dart';

/// Placeholder implementation with no real network call: simulates
/// latency and always succeeds (client-side validation already gated
/// obviously-bad input before this is invoked). Kept behind
/// [AuthRepository] so swapping in a real HTTP-backed implementation
/// later only requires changing where this is instantiated in
/// `main.dart`.
class MockAuthRepository implements AuthRepository {
  @override
  Future<AuthenticatedUser> signIn({
    required String identifier,
    required String password,
    required UserRole selectedRole,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    return AuthenticatedUser(
      id: DateTime.now().millisecondsSinceEpoch,
      username: identifier,
      token: 'mock-jwt-${DateTime.now().millisecondsSinceEpoch}',
      role: selectedRole,
    );
  }
}
