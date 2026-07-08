/// Base URL of the API Gateway (the app's only intended HTTP entry point).
///
/// Defaults to `http://168.62.52.205` (the deployed gateway on port 80).
/// Override for other targets via `--dart-define=API_BASE_URL=...`, e.g.:
/// - Android emulator against a local stack: `http://10.0.2.2`
/// - Flutter Web/desktop on the same machine as `docker compose`: `http://localhost`
/// - Physical device on the same LAN: `http://<host-lan-ip>`
class ApiConfig {
  const ApiConfig._();

  static const String gatewayBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://168.62.52.205',
  );

  /// WebSocket endpoint of the logistics live-tracking handler
  /// (`/ws/delivery/track`). This is NOT routed through the gateway, so it
  /// points at the logistics service directly (dev standalone port 8088).
  /// Override with `--dart-define=LOGISTICS_WS_URL=ws://<host>:<port>/ws/delivery/track`.
  ///
  /// NOTE: the deployed server only publishes the gateway (:80); until the
  /// logistics WS is exposed, live tracking won't connect (handled gracefully).
  static const String logisticsWsUrl = String.fromEnvironment(
    'LOGISTICS_WS_URL',
    defaultValue: 'ws://168.62.52.205:8088/ws/delivery/track',
  );
}
