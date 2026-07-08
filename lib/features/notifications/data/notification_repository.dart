import '../../../core/network/api_client.dart';

/// Registers the device's FCM token with the notifications-service through
/// the gateway.
///
/// ⚠️ Backend caveat: `POST /api/v1/notifications/register` requires an
/// `X-User-Id` header, but the API gateway's `HeaderPropagationFilter` only
/// forwards a whitelist that does NOT include it, so this header is dropped
/// before it reaches the service. We send it anyway (harmless, and works if
/// the gateway is patched to forward it or to inject the JWT `userId`). Until
/// then registration will fail with a 400 — handled gracefully by the caller.
class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  Future<void> registerDeviceToken({
    required String deviceToken,
    required String platform,
    required int userId,
  }) async {
    await _api.post(
      '/api/v1/notifications/register',
      body: {'deviceToken': deviceToken, 'platform': platform},
      headers: {'X-User-Id': userId.toString()},
    );
  }
}
