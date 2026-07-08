import 'package:flutter/material.dart';

/// Mirrors the logistics-service `DeliveryStatus` enum.
enum DeliveryStatus {
  inTransit,
  collected,
  completed,
  cancelledByInactivity,
  unknown;

  static DeliveryStatus fromApi(String? value) {
    switch (value) {
      case 'IN_TRANSIT':
        return DeliveryStatus.inTransit;
      case 'COLLECTED':
        return DeliveryStatus.collected;
      case 'COMPLETED':
        return DeliveryStatus.completed;
      case 'CANCELLED_BY_INACTIVITY':
        return DeliveryStatus.cancelledByInactivity;
      default:
        return DeliveryStatus.unknown;
    }
  }

  String get label {
    switch (this) {
      case DeliveryStatus.inTransit:
        return 'En tránsito';
      case DeliveryStatus.collected:
        return 'Recogida';
      case DeliveryStatus.completed:
        return 'Completada';
      case DeliveryStatus.cancelledByInactivity:
        return 'Cancelada por inactividad';
      case DeliveryStatus.unknown:
        return 'Desconocido';
    }
  }

  Color get color {
    switch (this) {
      case DeliveryStatus.inTransit:
        return Colors.blue;
      case DeliveryStatus.collected:
        return Colors.orange;
      case DeliveryStatus.completed:
        return Colors.green;
      case DeliveryStatus.cancelledByInactivity:
        return Colors.red;
      case DeliveryStatus.unknown:
        return Colors.grey;
    }
  }
}

/// Result of `POST /api/v1/deliveries` (logistics-service). The
/// `verification_token` is handed to the shelter to confirm receipt.
class Delivery {
  const Delivery({
    required this.deliveryId,
    required this.status,
    required this.verificationToken,
    this.createdAt,
  });

  final String deliveryId;
  final DeliveryStatus status;
  final String verificationToken;
  final String? createdAt;

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      deliveryId: json['delivery_id']?.toString() ?? '',
      status: DeliveryStatus.fromApi(json['status'] as String?),
      verificationToken: json['verification_token']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
    );
  }
}
