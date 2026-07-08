import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../auth/models/user_role.dart';
import '../controller/profile_controller.dart';
import '../models/create_profile_request.dart';
import '../widgets/location_picker_map.dart';

/// Onboarding form that creates/updates the user's profile. Reuses the Peru
/// vector map (via [LocationPickerMap]) to pick a location. Pops with `true`
/// on success so the caller can refresh.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  static const LatLng _limaCenter = LatLng(-12.0464, -77.0428);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _storageController = TextEditingController();

  bool _hasMobility = false;
  bool _hasColdTransport = false;
  LatLng _selected = _limaCenter;

  bool get _isOng => widget.role == UserRole.ong;

  @override
  void initState() {
    super.initState();
    final existing = context.read<ProfileController>().profile;
    if (existing != null) {
      _nameController.text = existing.name;
      _phoneController.text = existing.phone ?? '';
      _businessNameController.text = existing.businessName ?? '';
      _businessTypeController.text = existing.businessType ?? '';
      _storageController.text = existing.storageCapacity ?? '';
      _hasMobility = existing.hasMobility;
      _hasColdTransport = existing.hasColdTransport;
      if (existing.latitude != 0 || existing.longitude != 0) {
        _selected = LatLng(existing.latitude, existing.longitude);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _businessTypeController.dispose();
    _storageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final request = CreateProfileRequest(
      name: _nameController.text.trim(),
      latitude: _selected.latitude,
      longitude: _selected.longitude,
      phone: _phoneController.text.trim(),
      businessName: _businessNameController.text.trim(),
      businessType: _businessTypeController.text.trim(),
      hasMobility: _isOng ? _hasMobility : null,
      hasColdTransport: _isOng ? _hasColdTransport : null,
      storageCapacity: _isOng ? _storageController.text.trim() : null,
    );

    final ok = await context.read<ProfileController>().save(request);
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Ingresa un nombre' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Teléfono (opcional)'),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            if (!_isOng) ...[
              TextFormField(
                controller: _businessNameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del negocio (opcional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _businessTypeController,
                decoration: const InputDecoration(
                  labelText: 'Tipo de negocio (opcional)',
                ),
              ),
            ] else ...[
              TextFormField(
                controller: _storageController,
                decoration: const InputDecoration(
                  labelText: 'Capacidad de almacenamiento (opcional)',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Cuento con movilidad'),
                value: _hasMobility,
                onChanged: (v) => setState(() => _hasMobility = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Transporte refrigerado'),
                value: _hasColdTransport,
                onChanged: (v) => setState(() => _hasColdTransport = v),
              ),
            ],
            const SizedBox(height: 16),
            const Text('Ubicación', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 280,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LocationPickerMap(
                  initialCenter: _selected,
                  onChanged: (center) => _selected = center,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mueve el mapa para ubicar el pin en tu dirección.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Consumer<ProfileController>(
              builder: (context, controller, _) {
                final isSaving = controller.status == ProfileStatus.saving;
                final error = controller.errorMessage ??
                    controller.fieldErrors?.values.join('\n');
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (error != null) ...[
                      Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    ElevatedButton(
                      onPressed: isSaving ? null : _submit,
                      child: isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Guardar perfil'),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
