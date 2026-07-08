/// Raised when the API Gateway returns a non-2xx response we can attribute
/// to the request itself (validation, auth, not-found, server error).
///
/// [fieldErrors] carries the backend's flat `{field: message}` map that the
/// Java services return on `400` validation failures (same shape the auth
/// service uses), when present.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.fieldErrors,
  });

  final int statusCode;
  final String message;
  final Map<String, String>? fieldErrors;

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isValidation => statusCode == 400;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// The request never reached the server or produced an unparseable/transport
/// failure (connection refused, timeout, DNS, socket).
class NetworkException implements Exception {
  const NetworkException([
    this.message = 'No se pudo conectar con el servidor.',
  ]);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}
