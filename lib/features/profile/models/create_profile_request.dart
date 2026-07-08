/// Mirrors the donations-service `CreateProfileResource` request body for
/// `POST /api/v1/profiles`. The server infers `profileType` from the auth
/// role, so it is not sent here.
class CreateProfileRequest {
  const CreateProfileRequest({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.phone,
    this.businessName,
    this.businessType,
    this.hasMobility,
    this.hasColdTransport,
    this.storageCapacity,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String? phone;
  final String? businessName;
  final String? businessType;
  final bool? hasMobility;
  final bool? hasColdTransport;
  final String? storageCapacity;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
    };
    if (phone != null && phone!.isNotEmpty) map['phone'] = phone;
    if (businessName != null && businessName!.isNotEmpty) {
      map['businessName'] = businessName;
    }
    if (businessType != null && businessType!.isNotEmpty) {
      map['businessType'] = businessType;
    }
    if (hasMobility != null) map['hasMobility'] = hasMobility;
    if (hasColdTransport != null) map['hasColdTransport'] = hasColdTransport;
    if (storageCapacity != null && storageCapacity!.isNotEmpty) {
      map['storageCapacity'] = storageCapacity;
    }
    return map;
  }
}
