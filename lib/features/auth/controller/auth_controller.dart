import 'package:flutter/foundation.dart';

import '../../../core/session/session_controller.dart';
import '../data/auth_repository.dart';
import '../exceptions/auth_exceptions.dart';
import '../models/authenticated_user.dart';
import '../models/user_role.dart';

enum AuthStatus { idle, submitting, success, failure }

/// Depends only on the abstract [AuthRepository] — never instantiates
/// `MockAuthRepository` itself — so swapping to a real HTTP-backed
/// repository later doesn't require touching this class.
///
/// On a successful sign-in/sign-up it persists the user through
/// [SessionController] (which the app's `AuthGate` watches to route), and
/// [logout] clears it.
class AuthController extends ChangeNotifier {
  AuthController(this._repository, this._session);

  final AuthRepository _repository;
  final SessionController _session;

  AuthStatus _status = AuthStatus.idle;
  AuthenticatedUser? _user;
  String? _errorMessage;
  Map<String, String>? _fieldErrors;

  AuthStatus get status => _status;
  AuthenticatedUser? get user => _user;
  String? get errorMessage => _errorMessage;
  Map<String, String>? get fieldErrors => _fieldErrors;

  Future<void> signIn({
    required String identifier,
    required String password,
  }) async {
    _status = AuthStatus.submitting;
    _errorMessage = null;
    _fieldErrors = null;
    notifyListeners();

    await _run(() => _repository.signIn(
          identifier: identifier,
          password: password,
        ));
  }

  Future<void> signUp({
    required String username,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _status = AuthStatus.submitting;
    _errorMessage = null;
    _fieldErrors = null;
    notifyListeners();

    await _run(() => _repository.signUp(
          username: username,
          email: email,
          password: password,
          role: role,
        ));
  }

  /// Shared success/error handling for sign-in and sign-up: persists the
  /// session on success and maps the typed auth exceptions otherwise.
  Future<void> _run(Future<AuthenticatedUser> Function() action) async {
    try {
      final user = await action();
      _user = user;
      await _session.save(user);
      _status = AuthStatus.success;
    } on InvalidCredentialsException {
      _errorMessage = 'Usuario o contraseña incorrectos';
      _status = AuthStatus.failure;
    } on AuthValidationException catch (e) {
      _fieldErrors = e.fieldErrors;
      _status = AuthStatus.failure;
    } on AuthNetworkException catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.failure;
    } catch (_) {
      _errorMessage = 'Ocurrió un error inesperado. Intenta de nuevo.';
      _status = AuthStatus.failure;
    }

    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    _status = AuthStatus.idle;
    _errorMessage = null;
    _fieldErrors = null;
    await _session.clear();
    notifyListeners();
  }

  /// Resets a terminal status (success/failure) back to idle after the
  /// UI has consumed it, preventing duplicate navigation/error display
  /// on subsequent rebuilds.
  void acknowledgeStatus() {
    _status = AuthStatus.idle;
    notifyListeners();
  }
}
