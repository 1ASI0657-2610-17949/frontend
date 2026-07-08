import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/matching_repository.dart';
import '../models/matching.dart';

enum MatchingListStatus { idle, loading, ready, error }

/// Holds a shelter's offers/matchings and drives accept/reject actions.
class MatchingController extends ChangeNotifier {
  MatchingController(this._repository);

  final MatchingRepository _repository;

  MatchingListStatus _status = MatchingListStatus.idle;
  List<Matching> _matchings = const [];
  String? _errorMessage;

  /// matchingId currently being accepted/rejected (for per-row spinners).
  String? _actingOn;

  MatchingListStatus get status => _status;
  List<Matching> get matchings => _matchings;
  String? get errorMessage => _errorMessage;
  String? get actingOn => _actingOn;

  Future<void> loadForShelter(int shelterUserId) async {
    _status = MatchingListStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _matchings = await _repository.forShelter(shelterUserId);
      _status = MatchingListStatus.ready;
    } on NetworkException catch (e) {
      _errorMessage = e.message;
      _status = MatchingListStatus.error;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = MatchingListStatus.error;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar las ofertas.';
      _status = MatchingListStatus.error;
    }
    notifyListeners();
  }

  Future<bool> accept(String matchingId) =>
      _act(matchingId, _repository.accept);

  Future<bool> reject(String matchingId) =>
      _act(matchingId, _repository.reject);

  /// Runs an accept/reject and replaces the affected item in place. Returns
  /// true on success.
  Future<bool> _act(
    String matchingId,
    Future<Matching> Function(String) action,
  ) async {
    _actingOn = matchingId;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await action(matchingId);
      _matchings = [
        for (final m in _matchings)
          if (m.matchingId == matchingId) updated else m,
      ];
      _actingOn = null;
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _errorMessage = e.message;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'No se pudo completar la acción.';
    }
    _actingOn = null;
    notifyListeners();
    return false;
  }
}
