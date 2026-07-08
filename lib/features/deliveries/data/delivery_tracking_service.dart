import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/network/api_config.dart';
import '../models/courier_location.dart';

/// Wraps the logistics live-tracking WebSocket (`/ws/delivery/track`).
///
/// The server broadcasts every courier update to all connected clients, so
/// consumers filter [locations] by their `deliveryId`. Couriers push their
/// position with [sendLocation]. All failures are non-fatal: a broken socket
/// simply yields no updates (the deployed server may not expose the WS).
class DeliveryTrackingService {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  final StreamController<CourierLocation> _controller =
      StreamController<CourierLocation>.broadcast();
  bool _connected = false;

  /// Broadcast stream of parsed courier positions from the server.
  Stream<CourierLocation> get locations => _controller.stream;

  bool get isConnected => _connected;

  /// Opens the socket (idempotent). [url] defaults to
  /// [ApiConfig.logisticsWsUrl].
  void connect({String? url}) {
    if (_connected) return;
    final target = url ?? ApiConfig.logisticsWsUrl;
    try {
      final channel = WebSocketChannel.connect(Uri.parse(target));
      _channel = channel;
      _connected = true;
      _subscription = channel.stream.listen(
        _onFrame,
        onError: (Object e) {
          debugPrint('Tracking WS error: $e');
          _connected = false;
        },
        onDone: () => _connected = false,
        cancelOnError: false,
      );
    } catch (e) {
      debugPrint('Tracking WS connect failed: $e');
      _connected = false;
    }
  }

  /// Sends this courier's current position to the server.
  void sendLocation(CourierLocation location) {
    final channel = _channel;
    if (channel == null || !_connected) return;
    try {
      channel.sink.add(jsonEncode(location.toJson()));
    } catch (e) {
      debugPrint('Tracking WS send failed: $e');
    }
  }

  void _onFrame(dynamic frame) {
    try {
      final decoded = jsonDecode(frame as String);
      if (decoded is Map<String, dynamic>) {
        final location = CourierLocation.tryParse(decoded);
        if (location != null) _controller.add(location);
      }
    } catch (_) {
      // Ignore non-JSON / unexpected frames.
    }
  }

  Future<void> disconnect() async {
    _connected = false;
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
