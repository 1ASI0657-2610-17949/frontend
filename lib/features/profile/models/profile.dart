/// Mirrors the donations-service `ProfileResource`. A profile is created the
/// first time a user completes onboarding; [profileComplete] tells the app
/// whether to route to the setup screen.
class Profile {
  const Profile({
    required this.id,
    required this.userId,
    required this.profileType,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.profileComplete,
    this.phone,
    this.businessName,
    this.businessType,
    this.hasMobility = false,
    this.hasColdTransport = false,
    this.storageCapacity,
    this.reputationScore = 0,
    this.availabilityStatus,
  });

  final int id;
  final int userId;

  /// `DONOR` or `SHELTER` (derived server-side from the auth role).
  final String profileType;
  final String name;
  final String? phone;
  final double latitude;
  final double longitude;
  final bool profileComplete;
  final String? businessName;
  final String? businessType;
  final bool hasMobility;
  final bool hasColdTransport;
  final String? storageCapacity;
  final double reputationScore;
  final String? availabilityStatus;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      profileType: json['profileType'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      profileComplete: json['profileComplete'] as bool? ?? false,
      businessName: json['businessName'] as String?,
      businessType: json['businessType'] as String?,
      hasMobility: json['hasMobility'] as bool? ?? false,
      hasColdTransport: json['hasColdTransport'] as bool? ?? false,
      storageCapacity: json['storageCapacity'] as String?,
      reputationScore: (json['reputationScore'] as num?)?.toDouble() ?? 0,
      availabilityStatus: json['availabilityStatus'] as String?,
    );
  }
}
