import 'donation_status.dart';

/// The safety-review outcome embedded in a donation, once the AI/admin
/// review has run. Mirrors `SafetyReviewResource`.
class SafetyReview {
  const SafetyReview({
    this.decision,
    this.reason,
    this.reviewedAt,
    this.modelVersion,
    this.confidence,
  });

  final String? decision;
  final String? reason;
  final String? reviewedAt;
  final String? modelVersion;
  final double? confidence;

  factory SafetyReview.fromJson(Map<String, dynamic> json) {
    return SafetyReview(
      decision: json['decision'] as String?,
      reason: json['reason'] as String?,
      reviewedAt: json['reviewedAt'] as String?,
      modelVersion: json['modelVersion'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
    );
  }
}

/// Mirrors the donations-service `DonationResource`. Numeric-ish fields come
/// back as strings from the backend, so [quantityAmount] is kept as text.
class Donation {
  const Donation({
    required this.id,
    required this.donationId,
    required this.donorId,
    required this.foodType,
    required this.status,
    required this.quantityAmount,
    required this.quantityUnit,
    required this.address,
    this.pickupStartAt,
    this.pickupEndAt,
    this.evidenceUrls = const [],
    this.safetyReview,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String donationId;
  final int donorId;
  final String foodType;
  final DonationStatus status;
  final String quantityAmount;
  final String quantityUnit;
  final String address;
  final String? pickupStartAt;
  final String? pickupEndAt;
  final List<String> evidenceUrls;
  final SafetyReview? safetyReview;
  final String? createdAt;
  final String? updatedAt;

  factory Donation.fromJson(Map<String, dynamic> json) {
    final review = json['safetyReview'];
    return Donation(
      id: (json['id'] as num?)?.toInt() ?? 0,
      donationId: json['donationId'] as String? ?? '',
      donorId: (json['donorId'] as num?)?.toInt() ?? 0,
      foodType: json['foodType'] as String? ?? '',
      status: DonationStatus.fromApi(json['status'] as String?),
      quantityAmount: json['quantityAmount']?.toString() ?? '',
      quantityUnit: json['quantityUnit'] as String? ?? '',
      address: json['address'] as String? ?? '',
      pickupStartAt: json['pickupStartAt'] as String?,
      pickupEndAt: json['pickupEndAt'] as String?,
      evidenceUrls: (json['evidenceUrls'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      safetyReview: review is Map<String, dynamic>
          ? SafetyReview.fromJson(review)
          : null,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }
}
