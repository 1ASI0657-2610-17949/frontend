import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/create_profile_request.dart';
import '../models/profile.dart';

/// Talks to the donations-service profile endpoints through the gateway,
/// using the shared authenticated [ApiClient].
class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  /// `GET /api/v1/profiles/me` — returns the caller's profile, or `null`
  /// when none exists yet (backend answers `404`).
  Future<Profile?> getMyProfile() async {
    try {
      final json = await _api.get('/api/v1/profiles/me');
      if (json == null) return null;
      return Profile.fromJson(json as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.isNotFound) return null;
      rethrow;
    }
  }

  /// `POST /api/v1/profiles` — creates/updates the caller's own profile.
  Future<Profile> saveProfile(CreateProfileRequest request) async {
    final json = await _api.post('/api/v1/profiles', body: request.toJson());
    return Profile.fromJson(json as Map<String, dynamic>);
  }
}
