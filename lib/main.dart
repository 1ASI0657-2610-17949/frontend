import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/session/session_controller.dart';
import 'features/auth/controller/auth_controller.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/http_auth_repository.dart';
import 'features/deliveries/data/delivery_repository.dart';
import 'features/donations/controller/donation_controller.dart';
import 'features/donations/data/donation_repository.dart';
import 'features/matching/controller/matching_controller.dart';
import 'features/matching/data/matching_repository.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/notifications/notifications_service.dart';
import 'features/profile/controller/profile_controller.dart';
import 'features/profile/data/profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initFirebase();
  runApp(const MyApp());
}

/// Initializes Firebase (reads `google-services.json` on Android) and wires
/// the background message handler. Wrapped in try/catch so platforms without
/// Firebase config (e.g. desktop) still run — push is simply disabled there.
Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('Firebase not initialized: $e');
  }
}

class MyApp extends StatelessWidget {
  /// [authRepository] defaults to the real [HttpAuthRepository]; tests inject
  /// a `MockAuthRepository` instead so they don't depend on a running backend.
  const MyApp({super.key, AuthRepository? authRepository})
      : _authRepository = authRepository;

  final AuthRepository? _authRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionController>(
          create: (_) => SessionController(),
        ),
        // Token is resolved lazily on each request from the live session.
        Provider<ApiClient>(
          create: (ctx) => ApiClient(
            tokenProvider: () => ctx.read<SessionController>().token,
          ),
        ),
        Provider<ProfileRepository>(
          create: (ctx) => ProfileRepository(ctx.read<ApiClient>()),
        ),
        Provider<DonationRepository>(
          create: (ctx) => DonationRepository(ctx.read<ApiClient>()),
        ),
        Provider<MatchingRepository>(
          create: (ctx) => MatchingRepository(ctx.read<ApiClient>()),
        ),
        Provider<DeliveryRepository>(
          create: (ctx) => DeliveryRepository(ctx.read<ApiClient>()),
        ),
        Provider<NotificationRepository>(
          create: (ctx) => NotificationRepository(ctx.read<ApiClient>()),
        ),
        Provider<NotificationsService>(
          create: (ctx) =>
              NotificationsService(ctx.read<NotificationRepository>()),
        ),
        ChangeNotifierProvider<AuthController>(
          create: (ctx) => AuthController(
            _authRepository ?? HttpAuthRepository(),
            ctx.read<SessionController>(),
          ),
        ),
        ChangeNotifierProvider<ProfileController>(
          create: (ctx) => ProfileController(ctx.read<ProfileRepository>()),
        ),
        ChangeNotifierProvider<DonationController>(
          create: (ctx) => DonationController(ctx.read<DonationRepository>()),
        ),
        ChangeNotifierProvider<MatchingController>(
          create: (ctx) => MatchingController(ctx.read<MatchingRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Alimenta',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        ),
        home: const AuthGate(),
      ),
    );
  }
}
