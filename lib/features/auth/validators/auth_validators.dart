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
}
