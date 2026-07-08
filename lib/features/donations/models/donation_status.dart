import 'package:flutter/material.dart';

/// Mirrors the donations-service `DonationStatus` enum. [unknown] guards
/// against forward-compatible values the client doesn't recognize yet.
enum DonationStatus {
  pendingReview,
  underReview,
  approved,
  rejected,
  assigned,
  cancelled,
  expired,
  unknown;

  static DonationStatus fromApi(String? value) {
    switch (value) {
      case 'PENDING_REVIEW':
        return DonationStatus.pendingReview;
      case 'UNDER_REVIEW':
        return DonationStatus.underReview;
      case 'APPROVED':
        return DonationStatus.approved;
      case 'REJECTED':
        return DonationStatus.rejected;
      case 'ASSIGNED':
        return DonationStatus.assigned;
      case 'CANCELLED':
        return DonationStatus.cancelled;
      case 'EXPIRED':
        return DonationStatus.expired;
      default:
        return DonationStatus.unknown;
    }
  }

  String get label {
    switch (this) {
      case DonationStatus.pendingReview:
        return 'Pendiente de revisión';
      case DonationStatus.underReview:
        return 'En revisión';
      case DonationStatus.approved:
        return 'Aprobada';
      case DonationStatus.rejected:
        return 'Rechazada';
      case DonationStatus.assigned:
        return 'Asignada';
      case DonationStatus.cancelled:
        return 'Cancelada';
      case DonationStatus.expired:
        return 'Expirada';
      case DonationStatus.unknown:
        return 'Desconocido';
    }
  }

  Color get color {
    switch (this) {
      case DonationStatus.pendingReview:
      case DonationStatus.underReview:
        return Colors.orange;
      case DonationStatus.approved:
      case DonationStatus.assigned:
        return Colors.green;
      case DonationStatus.rejected:
      case DonationStatus.cancelled:
      case DonationStatus.expired:
        return Colors.red;
      case DonationStatus.unknown:
        return Colors.grey;
    }
  }
}
