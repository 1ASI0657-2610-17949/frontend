/// Client-side validation rules mirroring the real backend's constraints
/// on `SignInResource` (identifier max 100 chars, password 8-120 chars),
/// so behavior won't change once real 400 responses are wired up.
class AuthValidators {
  const AuthValidators._();

  static String? validateIdentifier(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Ingresa tu usuario o correo';
    }
    if (trimmed.length > 100) {
      return 'Máximo 100 caracteres';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final trimmed = value ?? '';
    if (trimmed.isEmpty) {
      return 'Ingresa tu contraseña';
    }
    if (trimmed.length < 8) {
      return 'Debe tener al menos 8 caracteres';
    }
    if (trimmed.length > 120) {
      return 'Máximo 120 caracteres';
    }
    return null;
  }

  /// Backend `SignUpResource.username`: required, 7–50 chars.
  static String? validateUsername(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Ingresa un nombre de usuario';
    }
    if (trimmed.length < 7) {
      return 'Debe tener al menos 7 caracteres';
    }
    if (trimmed.length > 50) {
      return 'Máximo 50 caracteres';
    }
    return null;
  }

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Backend `SignUpResource.email`: required, valid email.
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Ingresa tu correo';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Correo no válido';
    }
    return null;
  }
}
