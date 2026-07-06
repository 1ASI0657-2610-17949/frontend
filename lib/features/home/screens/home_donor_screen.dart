import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/controller/auth_controller.dart';
import '../../auth/models/authenticated_user.dart';
import '../../auth/screens/login_screen.dart';
import '../../map/widgets/map_view.dart';

/// Map-first home (InDriver-style): the map fills the screen right after
/// login; role-specific donor features will be overlaid on top of it later.
class HomeDonorScreen extends StatelessWidget {
  const HomeDonorScreen({super.key, required this.user});

  final AuthenticatedUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Donante'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () {
              context.read<AuthController>().logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text('Bienvenido, ${user.username}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
