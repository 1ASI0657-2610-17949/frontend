import 'package:latlong2/latlong.dart';

/// A live courier position received over / sent through the tracking
/// WebSocket. Wire format (snake_case) matches the logistics handler:
/// `{delivery_id, current_latitude, current_longitude}`.
class CourierLocation {
  const CourierLocation({
    required this.deliveryId,
    required this.latitude,
    required this.longitude,
  });

  final String deliveryId;
  final double latitude;
  final double longitude;

  LatLng get latLng => LatLng(latitude, longitude);

  Map<String, dynamic> toJson() => {
        'delivery_id': deliveryId,
        'current_latitude': latitude,
        'current_longitude': longitude,
      };

  /// Parses a broadcast frame. Accepts both the client field names
  /// (`current_latitude/longitude`) and common server variants
  /// (`latitude/longitude`) to be resilient to the broadcast shape.
  static CourierLocation? tryParse(Map<String, dynamic> json) {
    final id = json['delivery_id']?.toString();
    final lat = (json['current_latitude'] ?? json['latitude']) as num?;
    final lon = (json['current_longitude'] ?? json['longitude']) as num?;
    if (id == null || lat == null || lon == null) return null;
    return CourierLocation(
      deliveryId: id,
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
    );
  }
}
