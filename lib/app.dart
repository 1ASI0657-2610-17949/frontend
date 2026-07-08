import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/session/session_controller.dart';
import 'features/auth/models/user_role.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/screens/home_donor_screen.dart';
import 'features/home/screens/home_ong_screen.dart';
import 'features/notifications/notifications_service.dart';

/// Single source of truth for top-level routing: watches [SessionController]
/// and shows the login screen or the role home. Login/logout mutate the
/// session and this widget reacts — screens no longer navigate imperatively
/// for auth transitions. Restores any persisted session once on startup.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SessionController>().restore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();

    if (!session.isRestored) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final user = session.user;
    final notifications = context.read<NotificationsService>();
    if (user == null) {
      notifications.reset();
      return const LoginScreen();
    }

    // Idempotent: registers the FCM token for this user once per session.
    notifications.registerForUser(user.id);

    return user.role == UserRole.ong
        ? HomeOngScreen(user: user)
        : HomeDonorScreen(user: user);
  }
}
