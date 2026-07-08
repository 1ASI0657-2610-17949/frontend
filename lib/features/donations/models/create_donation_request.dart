/// Mirrors the donations-service `CreateDonationResource` body for
/// `POST /api/v1/donations`. Timestamps must be ISO-8601 instants (UTC).
class CreateDonationRequest {
  const CreateDonationRequest({
    required this.foodType,
    required this.quantityAmount,
    required this.quantityUnit,
    required this.pickupStartAt,
    required this.pickupEndAt,
    required this.address,
    this.evidenceUrls = const [],
  });

  final String foodType;
  final double quantityAmount;
  final String quantityUnit;
  final DateTime pickupStartAt;
  final DateTime pickupEndAt;
  final String address;
  final List<String> evidenceUrls;

  Map<String, dynamic> toJson() => {
        'foodType': foodType,
        'quantityAmount': quantityAmount,
        'quantityUnit': quantityUnit,
        'pickupStartAt': pickupStartAt.toUtc().toIso8601String(),
        'pickupEndAt': pickupEndAt.toUtc().toIso8601String(),
        'address': address,
        'evidenceUrls': evidenceUrls,
      };
}
