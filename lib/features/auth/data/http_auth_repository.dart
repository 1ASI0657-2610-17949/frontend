import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_config.dart';
import '../exceptions/auth_exceptions.dart';
import '../models/authenticated_user.dart';
import '../models/sign_in_request.dart';
import '../models/sign_up_request.dart';
import '../models/user_role.dart';
import 'auth_repository.dart';

/// Calls the real `POST /api/v1/auth/sign-in` through the API Gateway.
///
/// Error mapping matches confirmed backend behavior:
/// - 404 with an empty body means invalid credentials (the auth service
///   returns `ResponseEntity.notFound().build()` on bad identifier/password,
///   not a 401).
/// - 400 returns a flat `{field: message}` map on validation failure.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.gatewayBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  @override
  Future<AuthenticatedUser> signIn({
    required String identifier,
    required String password,
  }) async {
    final http.Response response;
    try {
      response = await _client.post(
        Uri.parse('$_baseUrl/api/v1/auth/sign-in'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(
          SignInRequest(identifier: identifier, password: password).toJson(),
        ),
      );
    } on Exception {
      throw const AuthNetworkException();
    }

    switch (response.statusCode) {
      case 200:
        return AuthenticatedUser.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      case 404:
        throw const InvalidCredentialsException();
      case 400:
        if (response.body.isEmpty) {
          throw const InvalidCredentialsException();
        }
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        throw AuthValidationException(
          decoded.map((key, value) => MapEntry(key, value.toString())),
        );
      default:
        throw AuthNetworkException(
          'Unexpected sign-in response: ${response.statusCode}',
        );
    }
  }

  /// `POST /api/v1/auth/sign-up` (201 on success, no token), then chains a
  /// [signIn] to obtain the JWT. A `400` returns the flat `{field: message}`
  /// validation map, same as sign-in.
  @override
  Future<AuthenticatedUser> signUp({
    required String username,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final http.Response response;
    try {
      response = await _client.post(
        Uri.parse('$_baseUrl/api/v1/auth/sign-up'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(
          SignUpRequest(
            username: username,
            email: email,
            password: password,
            role: role,
          ).toJson(),
        ),
      );
    } on Exception {
      throw const AuthNetworkException();
    }

    switch (response.statusCode) {
      case 200:
      case 201:
        // Sign-up doesn't return a token — authenticate to get one.
        return signIn(identifier: username, password: password);
      case 400:
        if (response.body.isEmpty) {
          throw const AuthNetworkException('Datos de registro inválidos.');
        }
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        throw AuthValidationException(
          decoded.map((key, value) => MapEntry(key, value.toString())),
        );
      case 409:
        throw const AuthValidationException({
          'username': 'El usuario o correo ya está registrado.',
        });
      default:
        throw AuthNetworkException(
          'Unexpected sign-up response: ${response.statusCode}',
        );
    }
  }
}
