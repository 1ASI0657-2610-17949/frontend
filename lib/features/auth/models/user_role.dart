/// User roles as defined by the auth backend's `Roles` enum
/// (`ROLE_ADMIN`, `ROLE_ONG`, `ROLE_DONOR`). Only donor/ong are
/// user-selectable in this app's UI; admin exists only because the
/// response contract allows it.
enum UserRole {
  donor,
  ong,
  admin;

  String get apiValue {
    switch (this) {
      case UserRole.donor:
        return 'ROLE_DONOR';
      case UserRole.ong:
        return 'ROLE_ONG';
      case UserRole.admin:
        return 'ROLE_ADMIN';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.donor:
        return 'Donante';
      case UserRole.ong:
        return 'ONG';
      case UserRole.admin:
        return 'Administrador';
    }
  }

  static UserRole fromApiValue(String value) {
    return UserRole.values.firstWhere(
      (role) => role.apiValue == value,
      orElse: () => throw ArgumentError('Unknown role value: $value'),
    );
  }
}
