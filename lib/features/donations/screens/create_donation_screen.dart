import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controller/donation_controller.dart';
import '../models/create_donation_request.dart';

/// Form for a donor to publish a new donation. Evidence image upload is a
/// follow-up (see plan "Fuera de alcance"), so `evidenceUrls` is sent empty.
class CreateDonationScreen extends StatefulWidget {
  const CreateDonationScreen({super.key});

  @override
  State<CreateDonationScreen> createState() => _CreateDonationScreenState();
}

class _CreateDonationScreenState extends State<CreateDonationScreen> {
  static const _units = ['kg', 'unidades', 'litros', 'porciones', 'bandejas'];

  final _formKey = GlobalKey<FormState>();
  final _foodTypeController = TextEditingController();
  final _quantityController = TextEditingController();
  final _addressController = TextEditingController();

  String _unit = _units.first;
  DateTime? _pickupStart;
  DateTime? _pickupEnd;

  @override
  void dispose() {
    _foodTypeController.dispose();
    _quantityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _selectStart() async {
    final result = await _pickDateTime(_pickupStart ?? DateTime.now());
    if (result != null) setState(() => _pickupStart = result);
  }

  Future<void> _selectEnd() async {
    final base = _pickupEnd ??
        (_pickupStart?.add(const Duration(hours: 2)) ??
            DateTime.now().add(const Duration(hours: 2)));
    final result = await _pickDateTime(base);
    if (result != null) setState(() => _pickupEnd = result);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickupStart == null || _pickupEnd == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Indica la ventana de recojo.')),
      );
      return;
    }
    if (!_pickupEnd!.isAfter(_pickupStart!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El fin debe ser posterior al inicio.')),
      );
      return;
    }

    final request = CreateDonationRequest(
      foodType: _foodTypeController.text.trim(),
      quantityAmount: double.parse(_quantityController.text.trim()),
      quantityUnit: _unit,
      pickupStartAt: _pickupStart!,
      pickupEndAt: _pickupEnd!,
      address: _addressController.text.trim(),
    );

    final created = await context.read<DonationController>().create(request);
    if (created != null && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  String _formatDateTime(DateTime? value) {
    if (value == null) return 'Seleccionar';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)} ${two(value.hour)}:${two(value.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva donación')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _foodTypeController,
              decoration: const InputDecoration(
                labelText: 'Tipo de comida',
                hintText: 'Ej. arroz con pollo',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(labelText: 'Cantidad'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final parsed = double.tryParse((v ?? '').trim());
                      if (parsed == null) return 'Número inválido';
                      if (parsed <= 0) return 'Debe ser mayor a 0';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unidad'),
                    items: _units
                        .map((u) =>
                            DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) => setState(() => _unit = v ?? _unit),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Dirección de recojo',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectStart,
                    icon: const Icon(Icons.schedule),
                    label: Text('Inicio: ${_formatDateTime(_pickupStart)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectEnd,
                    icon: const Icon(Icons.schedule),
                    label: Text('Fin: ${_formatDateTime(_pickupEnd)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Consumer<DonationController>(
              builder: (context, controller, _) {
                final error = controller.createError ??
                    controller.createFieldErrors?.values.join('\n');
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
                      onPressed: controller.isCreating ? null : _submit,
                      child: controller.isCreating
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Publicar donación'),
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
