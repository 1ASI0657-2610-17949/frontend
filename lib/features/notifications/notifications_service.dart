import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'data/notification_repository.dart';

/// Android notification channel used both by the manifest's
/// `default_notification_channel_id` (background) and by the local
/// notifications shown for foreground messages. Keep the id in sync with
/// AndroidManifest.xml.
const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'alimenta_high_importance',
  'Notificaciones Alimenta',
  description: 'Ofertas de donación, revisiones y entregas.',
  importance: Importance.high,
);

/// Background/terminated message handler. Must be a top-level function and
/// initialize Firebase in its own isolate. FCM auto-displays messages that
/// carry a `notification` payload, so there's nothing to do here yet beyond
/// ensuring the isolate is ready (extend for data-only messages later).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Owns the FCM lifecycle: permission, token retrieval + backend
/// registration, and foreground presentation via local notifications.
///
/// Safe to call on platforms/tests where Firebase was never initialized —
/// every entry point early-returns when `Firebase.apps` is empty.
class NotificationsService {
  NotificationsService(this._repository);

  final NotificationRepository _repository;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  int? _registeredUserId;

  /// A tapped notification's data payload, exposed so the app can react
  /// (e.g. navigate to an offer). Wired minimally for now.
  final ValueNotifier<Map<String, dynamic>?> lastOpenedPayload =
      ValueNotifier(null);

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  /// One-time setup: local-notifications channel, permission request, and
  /// foreground/opened message listeners.
  Future<void> init() async {
    if (_initialized || !_firebaseReady) return;
    _initialized = true;

    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        _emitPayload(response.payload);
      },
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    await FirebaseMessaging.instance.requestPermission();
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      lastOpenedPayload.value = message.data;
    });

    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      lastOpenedPayload.value = initial.data;
    }
  }

  /// Retrieves the FCM token and registers it for [userId]. Idempotent per
  /// user; also re-registers on token refresh. Registration failures are
  /// swallowed (see [NotificationRepository] for the gateway caveat).
  Future<void> registerForUser(int userId) async {
    if (!_firebaseReady) return;
    await init();
    if (_registeredUserId == userId) return;
    _registeredUserId = userId;

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _register(token, userId);
      }
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        _register(newToken, userId);
      });
    } catch (e) {
      debugPrint('FCM token registration skipped: $e');
    }
  }

  /// Clears the per-user state on logout so a different account re-registers.
  void reset() {
    _registeredUserId = null;
  }

  Future<void> _register(String token, int userId) async {
    try {
      await _repository.registerDeviceToken(
        deviceToken: token,
        platform: defaultTargetPlatform.name,
        userId: userId,
      );
    } catch (e) {
      // Expected until the gateway forwards X-User-Id — don't crash the app.
      debugPrint('Device token registration failed: $e');
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: message.data.isEmpty ? null : message.data.toString(),
    );
  }

  void _emitPayload(String? payload) {
    if (payload != null) {
      lastOpenedPayload.value = {'raw': payload};
    }
  }
}
