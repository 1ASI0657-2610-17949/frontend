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
