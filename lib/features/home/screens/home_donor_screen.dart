import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/controller/auth_controller.dart';
import '../../auth/models/authenticated_user.dart';
import '../../donations/controller/donation_controller.dart';
import '../../donations/models/donation.dart';
import '../../donations/screens/create_donation_screen.dart';
import '../../donations/screens/donation_detail_screen.dart';
import '../../donations/widgets/donation_status_chip.dart';
import '../../map/widgets/map_view.dart';
import '../../profile/controller/profile_controller.dart';
import '../../profile/screens/profile_setup_screen.dart';

/// Map-first donor home: the Peru map fills the screen with a bottom sheet
/// listing "my donations", a welcome chip, an onboarding banner when the
/// profile is incomplete, and a FAB to publish a new donation.
class HomeDonorScreen extends StatefulWidget {
  const HomeDonorScreen({super.key, required this.user});

  final AuthenticatedUser user;

  @override
  State<HomeDonorScreen> createState() => _HomeDonorScreenState();
}

class _HomeDonorScreenState extends State<HomeDonorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DonationController>().loadMyDonations();
      context.read<ProfileController>().load();
    });
  }

  Future<void> _createDonation() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CreateDonationScreen()),
    );
    if (created == true && mounted) {
      context.read<DonationController>().loadMyDonations();
    }
  }

  Future<void> _openProfileSetup() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProfileSetupScreen(role: widget.user.role),
      ),
    );
    if (saved == true && mounted) {
      context.read<ProfileController>().load();
    }
  }

  void _openDetail(Donation donation) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DonationDetailScreen(donation: donation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Donante'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => context.read<AuthController>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'newDonation',
        onPressed: _createDonation,
        icon: const Icon(Icons.add),
        label: const Text('Nueva donación'),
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
          Consumer<ProfileController>(
            builder: (context, profile, _) {
              if (!profile.needsSetup) return const SizedBox.shrink();
              return Positioned(
                left: 16,
                right: 16,
                top: 64,
                child: Material(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Completa tu perfil'),
                    trailing: TextButton(
                      onPressed: _openProfileSetup,
                      child: const Text('Completar'),
                    ),
                  ),
                ),
              );
            },
          ),
          _buildDonationsSheet(),
        ],
      ),
    );
  }

  Widget _buildDonationsSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.28,
      minChildSize: 0.12,
      maxChildSize: 0.85,
      builder: (context, scrollController) {
        return Material(
          elevation: 8,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          color: Theme.of(context).colorScheme.surface,
          child: Consumer<DonationController>(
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
                        'Mis donaciones',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        tooltip: 'Actualizar',
                        onPressed: () =>
                            context.read<DonationController>().loadMyDonations(),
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

  List<Widget> _buildListBody(DonationController controller) {
    switch (controller.status) {
      case DonationsStatus.loading:
      case DonationsStatus.idle:
        return const [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      case DonationsStatus.error:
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
              onPressed: () => controller.loadMyDonations(),
              child: const Text('Reintentar'),
            ),
          ),
        ];
      case DonationsStatus.ready:
        if (controller.donations.isEmpty) {
          return const [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Aún no has publicado donaciones.'),
              ),
            ),
          ];
        }
        return controller.donations
            .map(
              (d) => Card(
                child: ListTile(
                  title: Text(d.foodType),
                  subtitle: Text('${d.quantityAmount} ${d.quantityUnit}'),
                  trailing: DonationStatusChip(status: d.status),
                  onTap: () => _openDetail(d),
                ),
              ),
            )
            .toList();
    }
  }
}
