import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../exceptions/auth_exceptions.dart';
import '../models/authenticated_user.dart';
import '../models/user_role.dart';

enum AuthStatus { idle, submitting, success, failure }

/// Depends only on the abstract [AuthRepository] — never instantiates
/// `MockAuthRepository` itself — so swapping to a real HTTP-backed
/// repository later doesn't require touching this class.
class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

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
    required UserRole role,
  }) async {
    _status = AuthStatus.submitting;
    _errorMessage = null;
    _fieldErrors = null;
    notifyListeners();

    try {
      final user = await _repository.signIn(
        identifier: identifier,
        password: password,
        selectedRole: role,
      );
      _user = user;
      _status = AuthStatus.success;
    } on InvalidCredentialsException {
      _errorMessage = 'Usuario o contraseña incorrectos';
      _status = AuthStatus.failure;
    } on AuthValidationException catch (e) {
      _fieldErrors = e.fieldErrors;
      _status = AuthStatus.failure;
    } catch (_) {
      _errorMessage = 'Ocurrió un error inesperado. Intenta de nuevo.';
      _status = AuthStatus.failure;
    }

    notifyListeners();
  }

  void logout() {
    _user = null;
    _status = AuthStatus.idle;
    _errorMessage = null;
    _fieldErrors = null;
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
