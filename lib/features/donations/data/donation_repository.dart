import '../../../core/network/api_client.dart';
import '../models/create_donation_request.dart';
import '../models/donation.dart';

/// Talks to the donations-service donation endpoints through the gateway,
/// using the shared authenticated [ApiClient].
class DonationRepository {
  DonationRepository(this._api);

  final ApiClient _api;

  /// `POST /api/v1/donations` (role DONOR). `donorId` is taken from the JWT.
  Future<Donation> create(CreateDonationRequest request) async {
    final json = await _api.post('/api/v1/donations', body: request.toJson());
    return Donation.fromJson(json as Map<String, dynamic>);
  }

  /// `GET /api/v1/donations/my` — the caller's donations.
  Future<List<Donation>> myDonations() async {
    final json = await _api.get('/api/v1/donations/my');
    final list = (json as List?) ?? const [];
    return list
        .map((e) => Donation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// `GET /api/v1/donations/{id}`.
  Future<Donation> getById(String donationId) async {
    final json = await _api.get('/api/v1/donations/$donationId');
    return Donation.fromJson(json as Map<String, dynamic>);
  }
}
