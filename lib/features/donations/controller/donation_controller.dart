import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/donation_repository.dart';
import '../models/create_donation_request.dart';
import '../models/donation.dart';

enum DonationsStatus { idle, loading, ready, error }

/// Holds the donor's list of donations plus the create-in-flight state.
class DonationController extends ChangeNotifier {
  DonationController(this._repository);

  final DonationRepository _repository;

  DonationsStatus _status = DonationsStatus.idle;
  List<Donation> _donations = const [];
  String? _errorMessage;

  bool _creating = false;
  String? _createError;
  Map<String, String>? _createFieldErrors;

  DonationsStatus get status => _status;
  List<Donation> get donations => _donations;
  String? get errorMessage => _errorMessage;
  bool get isCreating => _creating;
  String? get createError => _createError;
  Map<String, String>? get createFieldErrors => _createFieldErrors;

  Future<void> loadMyDonations() async {
    _status = DonationsStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _donations = await _repository.myDonations();
      _status = DonationsStatus.ready;
    } on NetworkException catch (e) {
      _errorMessage = e.message;
      _status = DonationsStatus.error;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = DonationsStatus.error;
    } catch (_) {
      _errorMessage = 'No se pudieron cargar las donaciones.';
      _status = DonationsStatus.error;
    }
    notifyListeners();
  }

  /// Returns the created donation on success, or `null` on failure (see
  /// [createError] / [createFieldErrors]). Prepends it to the list.
  Future<Donation?> create(CreateDonationRequest request) async {
    _creating = true;
    _createError = null;
    _createFieldErrors = null;
    notifyListeners();
    try {
      final donation = await _repository.create(request);
      _donations = [donation, ..._donations];
      _creating = false;
      notifyListeners();
      return donation;
    } on ApiException catch (e) {
      _createFieldErrors = e.fieldErrors;
      _createError = e.fieldErrors == null ? e.message : null;
    } on NetworkException catch (e) {
      _createError = e.message;
    } catch (_) {
      _createError = 'No se pudo crear la donación.';
    }
    _creating = false;
    notifyListeners();
    return null;
  }
}
