import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/delivery_repository.dart';
import '../data/delivery_tracking_service.dart';
import '../models/courier_location.dart';
import '../models/delivery.dart';

enum DeliveryPhase { idle, starting, active, error }

/// Drives a single delivery: starting it, confirming receipt, and the live
/// tracking session (both receiving the courier's position and, in courier
/// mode, pushing this device's location).
class DeliveryController extends ChangeNotifier {
  DeliveryController(this._repository, this._tracking);

  final DeliveryRepository _repository;
  final DeliveryTrackingService _tracking;

  StreamSubscription<CourierLocation>? _trackingSub;

  DeliveryPhase _phase = DeliveryPhase.idle;
  Delivery? _delivery;
  String? _errorMessage;
  CourierLocation? _lastLocation;
  bool _sharingLocation = false;

  DeliveryPhase get phase => _phase;
  Delivery? get delivery => _delivery;
  String? get errorMessage => _errorMessage;
  CourierLocation? get lastLocation => _lastLocation;
  bool get isSharingLocation => _sharingLocation;

  /// Starts a delivery for a matched offer, then opens the tracking socket.
  Future<void> start({
    required String donationId,
    required String shelterId,
    required double restaurantLatitude,
    required double restaurantLongitude,
  }) async {
    _phase = DeliveryPhase.starting;
    _errorMessage = null;
    notifyListeners();
    try {
      _delivery = await _repository.start(
        donationId: donationId,
        shelterId: shelterId,
        restaurantLatitude: restaurantLatitude,
        restaurantLongitude: restaurantLongitude,
      );
      _phase = DeliveryPhase.active;
      _openTracking();
    } on NetworkException catch (e) {
      _errorMessage = e.message;
      _phase = DeliveryPhase.error;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _phase = DeliveryPhase.error;
    } catch (_) {
      _errorMessage = 'No se pudo iniciar la entrega.';
      _phase = DeliveryPhase.error;
    }
    notifyListeners();
  }

  /// Confirms the handoff with the verification token. Returns true on success.
  Future<bool> confirm(String verificationToken) async {
    final delivery = _delivery;
    if (delivery == null) return false;
    try {
      await _repository.confirm(
        deliveryId: delivery.deliveryId,
        verificationToken: verificationToken,
      );
      return true;
    } on NetworkException catch (e) {
      _errorMessage = e.message;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudo confirmar la entrega.';
    }
    notifyListeners();
    return false;
  }

  /// Toggles courier mode: when on, [pushLocation] streams device GPS to the
  /// server so watchers see this device move.
  void setSharingLocation(bool value) {
    _sharingLocation = value;
    notifyListeners();
  }

  /// Called by the screen with fresh GPS while sharing is on.
  void pushLocation(double latitude, double longitude) {
    final delivery = _delivery;
    if (delivery == null || !_sharingLocation) return;
    _tracking.sendLocation(CourierLocation(
      deliveryId: delivery.deliveryId,
      latitude: latitude,
      longitude: longitude,
    ));
  }

  void _openTracking() {
    _tracking.connect();
    _trackingSub = _tracking.locations.listen((location) {
      // Only surface positions for the delivery being tracked.
      if (_delivery != null && location.deliveryId == _delivery!.deliveryId) {
        _lastLocation = location;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _trackingSub?.cancel();
    _tracking.dispose();
    super.dispose();
  }
}
