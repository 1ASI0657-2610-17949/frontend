import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../matching/models/matching.dart';
import '../controller/delivery_controller.dart';
import '../data/delivery_repository.dart';
import '../data/delivery_tracking_service.dart';
import '../widgets/delivery_tracking_map.dart';

/// Coordinates a delivery for an accepted offer: start it, track the courier
/// live on the map, share this device's location (courier mode), and confirm
/// receipt with the verification token.
class DeliveryScreen extends StatelessWidget {
  const DeliveryScreen({super.key, required this.matching});

  final Matching matching;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DeliveryController>(
      create: (ctx) => DeliveryController(
        ctx.read<DeliveryRepository>(),
        DeliveryTrackingService(),
      ),
      child: _DeliveryView(matching: matching),
    );
  }
}

class _DeliveryView extends StatefulWidget {
  const _DeliveryView({required this.matching});

  final Matching matching;

  @override
  State<_DeliveryView> createState() => _DeliveryViewState();
}

class _DeliveryViewState extends State<_DeliveryView> {
  StreamSubscription<Position>? _positionSub;

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }

  Future<void> _toggleCourierMode(bool value) async {
    final controller = context.read<DeliveryController>();
    controller.setSharingLocation(value);
    if (value) {
      await _startGpsStream();
    } else {
      await _positionSub?.cancel();
      _positionSub = null;
    }
  }

  Future<void> _startGpsStream() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).listen((position) {
        if (mounted) {
          context
              .read<DeliveryController>()
              .pushLocation(position.latitude, position.longitude);
        }
      });
    } catch (_) {
      // GPS unavailable (e.g. desktop) — courier mode simply won't stream.
    }
  }

  Future<void> _confirm() async {
    final controller = context.read<DeliveryController>();
    final tokenController = TextEditingController(
      text: controller.delivery?.verificationToken ?? '',
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar recepción'),
        content: TextField(
          controller: tokenController,
          decoration: const InputDecoration(labelText: 'Token de verificación'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await controller.confirm(tokenController.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Entrega confirmada'
            : (controller.errorMessage ?? 'No se pudo confirmar.')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrega')),
      body: Consumer<DeliveryController>(
        builder: (context, controller, _) {
          if (controller.delivery == null) {
            return _buildStart(controller);
          }
          return _buildActive(controller);
        },
      ),
    );
  }

  Widget _buildStart(DeliveryController controller) {
    final isStarting = controller.phase == DeliveryPhase.starting;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_shipping, size: 64, color: Colors.blue),
            const SizedBox(height: 16),
            const Text(
              'Inicia la entrega para coordinar el recojo y seguir al '
              'repartidor en tiempo real.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (controller.errorMessage != null) ...[
              Text(
                controller.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton.icon(
              onPressed: isStarting
                  ? null
                  : () => controller.start(
                        donationId: widget.matching.donationId,
                        shelterId: widget.matching.shelterId,
                        restaurantLatitude: widget.matching.pickupLatitude,
                        restaurantLongitude: widget.matching.pickupLongitude,
                      ),
              icon: isStarting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: const Text('Iniciar entrega'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActive(DeliveryController controller) {
    final delivery = controller.delivery!;
    final m = widget.matching;
    return Column(
      children: [
        Expanded(
          child: DeliveryTrackingMap(
            pickup: LatLng(m.pickupLatitude, m.pickupLongitude),
            shelter: LatLng(m.shelterLatitude, m.shelterLongitude),
            courier: controller.lastLocation?.latLng,
          ),
        ),
        Material(
          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(delivery.status.label),
                      backgroundColor: delivery.status.color.withValues(
                        alpha: 0.15,
                      ),
                    ),
                    const Spacer(),
                    if (controller.lastLocation == null)
                      const Text('Sin señal del repartidor aún',
                          style: TextStyle(fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                SelectableText(
                  'Token: ${delivery.verificationToken}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Modo repartidor (compartir ubicación)'),
                  value: controller.isSharingLocation,
                  onChanged: _toggleCourierMode,
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _confirm,
                    icon: const Icon(Icons.verified),
                    label: const Text('Confirmar recepción'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
