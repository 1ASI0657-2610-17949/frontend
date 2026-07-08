import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/models/authenticated_user.dart';

/// Holds the authenticated user for the whole app and persists it across
/// restarts, so the JWT survives a cold start and can be attached to every
/// request via [token]. This replaces the previously in-memory-only session.
///
/// Wire [token] into `ApiClient(tokenProvider: session.token)` so all
/// authenticated requests carry the bearer token automatically.
class SessionController extends ChangeNotifier {
  SessionController({SharedPreferences? prefs}) : _prefs = prefs;

  static const _storageKey = 'session.user';

  SharedPreferences? _prefs;
  AuthenticatedUser? _user;
  bool _restored = false;

  AuthenticatedUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isRestored => _restored;

  /// Current bearer token or `null` — pass this as the `TokenProvider`.
  String? get token => _user?.token;

  /// Loads any persisted session. Call once at startup before deciding
  /// which screen to show.
  Future<void> restore() async {
    final prefs = await _prefsOrNull();
    final raw = prefs?.getString(_storageKey);
    if (raw != null) {
      try {
        _user = AuthenticatedUser.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {
        // Corrupt/incompatible payload — drop it and start fresh.
        await prefs?.remove(_storageKey);
        _user = null;
      }
    }
    _restored = true;
    notifyListeners();
  }

  /// Persists [user] as the active session and notifies listeners.
  Future<void> save(AuthenticatedUser user) async {
    _user = user;
    final prefs = await _prefsOrNull();
    await prefs?.setString(_storageKey, jsonEncode(user.toJson()));
    notifyListeners();
  }

  /// Clears the session on logout.
  Future<void> clear() async {
    _user = null;
    final prefs = await _prefsOrNull();
    await prefs?.remove(_storageKey);
    notifyListeners();
  }

  /// Returns the shared preferences instance, or `null` when the platform
  /// plugin is unavailable (e.g. widget tests without mock values). In that
  /// case the session degrades gracefully to in-memory only.
  Future<SharedPreferences?> _prefsOrNull() async {
    if (_prefs != null) return _prefs;
    try {
      return _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }
}
