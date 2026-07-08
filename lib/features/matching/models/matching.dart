import 'matching_status.dart';

/// Mirrors the matching-service `MatchingResource`. Represents an offer of a
/// donation to a shelter, with the computed logistics estimates.
class Matching {
  const Matching({
    required this.matchingId,
    required this.donationId,
    required this.shelterId,
    required this.status,
    required this.attemptNumber,
    required this.distanceKm,
    required this.estimatedTravelMinutes,
    required this.estimatedTotalMinutes,
    required this.score,
    this.rejectionReasons = const [],
    this.pickupLatitude = 0,
    this.pickupLongitude = 0,
    this.shelterLatitude = 0,
    this.shelterLongitude = 0,
  });

  final String matchingId;
  final String donationId;
  final String shelterId;
  final MatchingStatus status;
  final int attemptNumber;
  final double distanceKm;
  final int estimatedTravelMinutes;
  final int estimatedTotalMinutes;
  final double score;
  final List<String> rejectionReasons;
  final double pickupLatitude;
  final double pickupLongitude;
  final double shelterLatitude;
  final double shelterLongitude;

  factory Matching.fromJson(Map<String, dynamic> json) {
    return Matching(
      matchingId: json['matchingId'] as String? ?? '',
      donationId: json['donationId'] as String? ?? '',
      shelterId: json['shelterId'] as String? ?? '',
      status: MatchingStatus.fromApi(json['status'] as String?),
      attemptNumber: (json['attemptNumber'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      estimatedTravelMinutes:
          (json['estimatedTravelMinutes'] as num?)?.toInt() ?? 0,
      estimatedTotalMinutes:
          (json['estimatedTotalMinutes'] as num?)?.toInt() ?? 0,
      score: (json['score'] as num?)?.toDouble() ?? 0,
      rejectionReasons: (json['rejectionReasons'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      pickupLatitude: (json['pickupLatitude'] as num?)?.toDouble() ?? 0,
      pickupLongitude: (json['pickupLongitude'] as num?)?.toDouble() ?? 0,
      shelterLatitude: (json['shelterLatitude'] as num?)?.toDouble() ?? 0,
      shelterLongitude: (json['shelterLongitude'] as num?)?.toDouble() ?? 0,
    );
  }
}
