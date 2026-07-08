import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../matching/data/matching_repository.dart';
import '../../matching/models/matching.dart';
import '../../matching/widgets/matching_status_chip.dart';
import '../data/donation_repository.dart';
import '../models/donation.dart';
import '../widgets/donation_status_chip.dart';

/// Read-only detail of a single donation, including the safety-review result
/// and how it was matched to a shelter. Pull to refresh re-fetches both.
class DonationDetailScreen extends StatefulWidget {
  const DonationDetailScreen({super.key, required this.donation});

  final Donation donation;

  @override
  State<DonationDetailScreen> createState() => _DonationDetailScreenState();
}

class _DonationDetailScreenState extends State<DonationDetailScreen> {
  late Donation _donation = widget.donation;
  List<Matching> _matchings = const [];
  bool _matchingsLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMatchings());
  }

  Future<void> _loadMatchings() async {
    try {
      final matchings = await context
          .read<MatchingRepository>()
          .forDonation(_donation.donationId);
      if (mounted) {
        setState(() {
          _matchings = matchings;
          _matchingsLoaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _matchingsLoaded = true);
    }
  }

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
    await _loadMatchings();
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
            const SizedBox(height: 24),
            Text(
              'Emparejamiento',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _buildMatchings(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchings(BuildContext context) {
    if (!_matchingsLoaded) {
      return const Card(
        child: ListTile(
          leading: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          title: Text('Buscando emparejamiento…'),
        ),
      );
    }
    if (_matchings.isEmpty) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.hourglass_empty),
          title: Text('Aún sin emparejar'),
          subtitle: Text(
            'Cuando la donación se apruebe se ofrecerá a un albergue.',
          ),
        ),
      );
    }
    return Column(
      children: _matchings
          .map(
            (m) => Card(
              child: ListTile(
                title: Text('Albergue ${m.shelterId}'),
                subtitle: Text(
                  '${m.distanceKm.toStringAsFixed(1)} km · ~${m.estimatedTotalMinutes} min',
                ),
                trailing: MatchingStatusChip(status: m.status),
              ),
            ),
          )
          .toList(),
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
