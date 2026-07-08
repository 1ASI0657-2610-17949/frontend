import '../../../core/network/api_client.dart';
import '../models/matching.dart';

/// Talks to the matching-service through the gateway using the shared
/// authenticated [ApiClient].
class MatchingRepository {
  MatchingRepository(this._api);

  final ApiClient _api;

  /// `GET /api/v1/matching?shelterId={id}` — the offers/matchings addressed
  /// to this shelter. `shelterId` is the string form of the user id.
  Future<List<Matching>> forShelter(int shelterUserId) async {
    final json = await _api.get(
      '/api/v1/matching',
      query: {'shelterId': shelterUserId.toString()},
    );
    final list = (json as List?) ?? const [];
    return list
        .map((e) => Matching.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `GET /api/v1/matching?donationId={id}` — the matchings for a donation,
  /// letting the donor see how their donation was matched.
  Future<List<Matching>> forDonation(String donationId) async {
    final json = await _api.get(
      '/api/v1/matching',
      query: {'donationId': donationId},
    );
    final list = (json as List?) ?? const [];
    return list
        .map((e) => Matching.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `POST /api/v1/matching/{id}/accept`.
  Future<Matching> accept(String matchingId) async {
    final json = await _api.post('/api/v1/matching/$matchingId/accept');
    return Matching.fromJson(json as Map<String, dynamic>);
  }

  /// `POST /api/v1/matching/{id}/reject`.
  Future<Matching> reject(String matchingId) async {
    final json = await _api.post('/api/v1/matching/$matchingId/reject');
    return Matching.fromJson(json as Map<String, dynamic>);
  }
}
