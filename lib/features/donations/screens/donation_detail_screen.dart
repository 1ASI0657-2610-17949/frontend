import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/donation_repository.dart';
import '../models/donation.dart';
import '../widgets/donation_status_chip.dart';

/// Read-only detail of a single donation, including the safety-review result
/// once the backend has processed it. Pull to refresh re-fetches by id.
class DonationDetailScreen extends StatefulWidget {
  const DonationDetailScreen({super.key, required this.donation});

  final Donation donation;

  @override
  State<DonationDetailScreen> createState() => _DonationDetailScreenState();
}

class _DonationDetailScreenState extends State<DonationDetailScreen> {
  late Donation _donation = widget.donation;

  Future<void> _refresh() async {
    try {
      final fresh = await context
          .read<DonationRepository>()
          .getById(_donation.donationId);
      if (mounted) setState(() => _donation = fresh);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo actualizar.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _donation;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de donación')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    d.foodType,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                DonationStatusChip(status: d.status),
              ],
            ),
            const SizedBox(height: 16),
            _row('Cantidad', '${d.quantityAmount} ${d.quantityUnit}'),
            _row('Dirección', d.address),
            _row('Recojo desde', d.pickupStartAt ?? '—'),
            _row('Recojo hasta', d.pickupEndAt ?? '—'),
            _row('ID', d.donationId),
            const SizedBox(height: 24),
            Text(
              'Revisión de seguridad alimentaria',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _buildSafetyReview(context, d),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyReview(BuildContext context, Donation d) {
    final review = d.safetyReview;
    if (review == null || review.decision == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.hourglass_empty),
          title: Text('Aún sin revisar'),
          subtitle: Text('La donación se evaluará automáticamente.'),
        ),
      );
    }
    final approved = review.decision == 'APPROVED';
    return Card(
      child: ListTile(
        leading: Icon(
          approved ? Icons.check_circle : Icons.cancel,
          color: approved ? Colors.green : Colors.red,
        ),
        title: Text(approved ? 'Aprobada' : 'Rechazada'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (review.reason != null) Text(review.reason!),
            if (review.confidence != null)
              Text('Confianza: ${(review.confidence! * 100).toStringAsFixed(0)}%'),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
