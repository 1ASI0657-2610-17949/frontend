/// Mirrors the real backend's 404-empty-body behavior on invalid
/// sign-in credentials.
class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();
}

/// Mirrors the real backend's 400 response with a flat field->message
/// map on validation failure.
class AuthValidationException implements Exception {
  const AuthValidationException(this.fieldErrors);

  final Map<String, String> fieldErrors;
}

/// Request never reached the server or the server returned something
/// outside the documented sign-in contract (connection refused, timeout,
/// 5xx, unparseable body).
class AuthNetworkException implements Exception {
  const AuthNetworkException([
    this.message = 'No se pudo conectar con el servidor.',
  ]);

  final String message;
}
