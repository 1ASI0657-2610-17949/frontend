import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../home/screens/home_donor_screen.dart';
import '../../home/screens/home_ong_screen.dart';
import '../controller/auth_controller.dart';
import '../models/user_role.dart';
import '../validators/auth_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.donor;

  late AuthController _authController;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _authController = context.read<AuthController>();
    _authController.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChanged);
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onAuthChanged() {
    if (_authController.status == AuthStatus.success) {
      final user = _authController.user!;
      _authController.acknowledgeStatus();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => user.role == UserRole.ong
              ? HomeOngScreen(user: user)
              : HomeDonorScreen(user: user),
        ),
      );
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthController>().signIn(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _identifierController,
                    decoration: const InputDecoration(
                      labelText: 'Usuario o correo',
                    ),
                    validator: AuthValidators.validateIdentifier,
                    key: const Key('identifierField'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Contraseña',
                    ),
                    obscureText: true,
                    validator: AuthValidators.validatePassword,
                    key: const Key('passwordField'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<UserRole>(
                    key: const Key('roleDropdown'),
                    initialValue: _selectedRole,
                    decoration: const InputDecoration(labelText: 'Rol'),
                    items: const [
                      DropdownMenuItem(
                        value: UserRole.donor,
                        child: Text('Donante'),
                      ),
                      DropdownMenuItem(
                        value: UserRole.ong,
                        child: Text('ONG'),
                      ),
                    ],
                    onChanged: (role) {
                      if (role != null) {
                        setState(() => _selectedRole = role);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  Consumer<AuthController>(
                    builder: (context, controller, _) {
                      final isSubmitting =
                          controller.status == AuthStatus.submitting;
                      final errorText =
                          controller.errorMessage ??
                          controller.fieldErrors?.values.join('\n');

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (errorText != null) ...[
                            Text(
                              errorText,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          ElevatedButton(
                            key: const Key('submitButton'),
                            onPressed: isSubmitting ? null : _submit,
                            child: isSubmitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Ingresar'),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
