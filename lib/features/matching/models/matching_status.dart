import 'package:flutter/material.dart';

/// Mirrors the matching-service `MatchingStatus` enum. [unknown] guards
/// against values the client doesn't recognize yet.
enum MatchingStatus {
  pendingEvaluation,
  candidateEligible,
  candidateRejected,
  offerSent,
  accepted,
  rejected,
  expired,
  assigned,
  unknown;

  static MatchingStatus fromApi(String? value) {
    switch (value) {
      case 'PENDING_EVALUATION':
        return MatchingStatus.pendingEvaluation;
      case 'CANDIDATE_ELIGIBLE':
        return MatchingStatus.candidateEligible;
      case 'CANDIDATE_REJECTED':
        return MatchingStatus.candidateRejected;
      case 'OFFER_SENT':
        return MatchingStatus.offerSent;
      case 'ACCEPTED':
        return MatchingStatus.accepted;
      case 'REJECTED':
        return MatchingStatus.rejected;
      case 'EXPIRED':
        return MatchingStatus.expired;
      case 'ASSIGNED':
        return MatchingStatus.assigned;
      default:
        return MatchingStatus.unknown;
    }
  }

  /// Only `OFFER_SENT` is actionable by the shelter (accept/reject).
  bool get isActionable => this == MatchingStatus.offerSent;

  String get label {
    switch (this) {
      case MatchingStatus.pendingEvaluation:
        return 'En evaluación';
      case MatchingStatus.candidateEligible:
        return 'Candidato elegible';
      case MatchingStatus.candidateRejected:
        return 'Descartado';
      case MatchingStatus.offerSent:
        return 'Oferta recibida';
      case MatchingStatus.accepted:
        return 'Aceptada';
      case MatchingStatus.rejected:
        return 'Rechazada';
      case MatchingStatus.expired:
        return 'Expirada';
      case MatchingStatus.assigned:
        return 'Asignada';
      case MatchingStatus.unknown:
        return 'Desconocido';
    }
  }

  Color get color {
    switch (this) {
      case MatchingStatus.offerSent:
        return Colors.blue;
      case MatchingStatus.accepted:
      case MatchingStatus.assigned:
        return Colors.green;
      case MatchingStatus.candidateEligible:
      case MatchingStatus.pendingEvaluation:
        return Colors.orange;
      case MatchingStatus.rejected:
      case MatchingStatus.candidateRejected:
      case MatchingStatus.expired:
        return Colors.red;
      case MatchingStatus.unknown:
        return Colors.grey;
    }
  }
}
