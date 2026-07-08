import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/controller/auth_controller.dart';
import '../../auth/models/authenticated_user.dart';
import '../../deliveries/screens/delivery_screen.dart';
import '../../donations/data/donation_repository.dart';
import '../../donations/screens/donation_detail_screen.dart';
import '../../map/widgets/map_view.dart';
import '../../matching/models/matching_status.dart';
import '../../matching/controller/matching_controller.dart';
import '../../matching/models/matching.dart';
import '../../matching/widgets/matching_status_chip.dart';

/// Map-first NGO home: the Peru map fills the screen with a bottom sheet
/// listing the shelter's offers (matchings). Actionable offers (`OFFER_SENT`)
/// can be accepted or rejected; tapping an offer opens the donation detail.
class HomeOngScreen extends StatefulWidget {
  const HomeOngScreen({super.key, required this.user});

  final AuthenticatedUser user;

  @override
  State<HomeOngScreen> createState() => _HomeOngScreenState();
}

class _HomeOngScreenState extends State<HomeOngScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadOffers();
    });
  }

  void _loadOffers() {
    context.read<MatchingController>().loadForShelter(widget.user.id);
  }

  Future<void> _openDonation(Matching matching) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final donation = await context
          .read<DonationRepository>()
          .getById(matching.donationId);
      if (!mounted) return;
      navigator.push(
        MaterialPageRoute(
          builder: (_) => DonationDetailScreen(donation: donation),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la donación.')),
      );
    }
  }

  void _openDelivery(Matching m) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DeliveryScreen(matching: m)),
    );
  }

  Future<void> _accept(Matching m) async {
    final ok = await context.read<MatchingController>().accept(m.matchingId);
    _showResult(ok, 'Oferta aceptada');
  }

  Future<void> _reject(Matching m) async {
    final ok = await context.read<MatchingController>().reject(m.matchingId);
    _showResult(ok, 'Oferta rechazada');
  }

  void _showResult(bool ok, String successMessage) {
    if (!mounted) return;
    final controller = context.read<MatchingController>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? successMessage
            : (controller.errorMessage ?? 'No se pudo completar la acción.')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home ONG'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => context.read<AuthController>().logout(),
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: MapView()),
          Positioned(
            left: 16,
            top: 16,
            child: Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(20),
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('Bienvenido, ${widget.user.username}'),
              ),
            ),
          ),
          _buildOffersSheet(),
        ],
      ),
    );
  }

  Widget _buildOffersSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.30,
      minChildSize: 0.12,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return Material(
          elevation: 8,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          color: Theme.of(context).colorScheme.surface,
          child: Consumer<MatchingController>(
            builder: (context, controller, _) {
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ofertas para tu albergue',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Actualizar',
                        onPressed: _loadOffers,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._buildListBody(controller),
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _buildListBody(MatchingController controller) {
    switch (controller.status) {
      case MatchingListStatus.loading:
      case MatchingListStatus.idle:
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      case MatchingListStatus.error:
        return [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              controller.errorMessage ?? 'Error al cargar.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: _loadOffers,
              child: const Text('Reintentar'),
            ),
          ),
        ];
      case MatchingListStatus.ready:
        if (controller.matchings.isEmpty) {
          return const [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('No tienes ofertas por ahora.')),
            ),
          ];
        }
        return controller.matchings
            .map((m) => _offerCard(m, controller.actingOn == m.matchingId))
            .toList();
    }
  }

  Widget _offerCard(Matching m, bool isActing) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Donación ${m.donationId.length > 8 ? '${m.donationId.substring(0, 8)}…' : m.donationId}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                MatchingStatusChip(status: m.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${m.distanceKm.toStringAsFixed(1)} km · ~${m.estimatedTotalMinutes} min',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _openDonation(m),
                  icon: const Icon(Icons.visibility, size: 18),
                  label: const Text('Ver donación'),
                ),
                const Spacer(),
                if (m.status == MatchingStatus.accepted)
                  ElevatedButton.icon(
                    onPressed: () => _openDelivery(m),
                    icon: const Icon(Icons.local_shipping, size: 18),
                    label: const Text('Coordinar entrega'),
                  ),
                if (m.status.isActionable) ...[
                  if (isActing)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else ...[
                    OutlinedButton(
                      onPressed: () => _reject(m),
                      child: const Text('Rechazar'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _accept(m),
                      child: const Text('Aceptar'),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
