import '../../../core/network/api_client.dart';
import '../models/delivery.dart';

/// Talks to the logistics-service delivery endpoints through the gateway
/// (`/api/v1/deliveries/**`). Bodies use snake_case, matching the service.
class DeliveryRepository {
  DeliveryRepository(this._api);

  final ApiClient _api;

  /// `POST /api/v1/deliveries` — starts a delivery, returning its id and the
  /// verification token the shelter uses to confirm receipt.
  Future<Delivery> start({
    required String donationId,
    required String shelterId,
    required double restaurantLatitude,
    required double restaurantLongitude,
  }) async {
    final json = await _api.post('/api/v1/deliveries', body: {
      'donation_id': donationId,
      'shelter_id': shelterId,
      'restaurant_latitude': restaurantLatitude,
      'restaurant_longitude': restaurantLongitude,
    });
    return Delivery.fromJson(json as Map<String, dynamic>);
  }

  /// `POST /api/v1/deliveries/{id}/confirm` — shelter confirms the handoff.
  Future<void> confirm({
    required String deliveryId,
    required String verificationToken,
  }) async {
    await _api.post(
      '/api/v1/deliveries/$deliveryId/confirm',
      body: {'verification_token': verificationToken},
    );
  }

  /// `POST /api/v1/deliveries/{id}/archive` — closes out a completed delivery.
  Future<void> archive({
    required String deliveryId,
    required double destinationLatitude,
    required double destinationLongitude,
  }) async {
    await _api.post(
      '/api/v1/deliveries/$deliveryId/archive',
      body: {
        'destination_latitude': destinationLatitude,
        'destination_longitude': destinationLongitude,
      },
    );
  }
}
