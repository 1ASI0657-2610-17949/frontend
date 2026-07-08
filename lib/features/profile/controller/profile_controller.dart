import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/profile_repository.dart';
import '../models/create_profile_request.dart';
import '../models/profile.dart';

enum ProfileStatus { idle, loading, saving, ready, error }

/// Loads and persists the current user's profile. The donor home reads
/// [profile] to decide whether to prompt onboarding ([needsSetup]).
class ProfileController extends ChangeNotifier {
  ProfileController(this._repository);

  final ProfileRepository _repository;

  ProfileStatus _status = ProfileStatus.idle;
  Profile? _profile;
  String? _errorMessage;
  Map<String, String>? _fieldErrors;

  ProfileStatus get status => _status;
  Profile? get profile => _profile;
  String? get errorMessage => _errorMessage;
  Map<String, String>? get fieldErrors => _fieldErrors;

  /// True once we've loaded and there is no complete profile yet.
  bool get needsSetup =>
      _status == ProfileStatus.ready &&
      (_profile == null || !_profile!.profileComplete);

  Future<void> load() async {
    _status = ProfileStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _profile = await _repository.getMyProfile();
      _status = ProfileStatus.ready;
    } on NetworkException catch (e) {
      _errorMessage = e.message;
      _status = ProfileStatus.error;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = ProfileStatus.error;
    } catch (_) {
      _errorMessage = 'No se pudo cargar el perfil.';
      _status = ProfileStatus.error;
    }
    notifyListeners();
  }

  /// Returns true on success. On validation failure exposes [fieldErrors].
  Future<bool> save(CreateProfileRequest request) async {
    _status = ProfileStatus.saving;
    _errorMessage = null;
    _fieldErrors = null;
    notifyListeners();
    try {
      _profile = await _repository.saveProfile(request);
      _status = ProfileStatus.ready;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _fieldErrors = e.fieldErrors;
      _errorMessage = e.fieldErrors == null ? e.message : null;
      _status = ProfileStatus.error;
    } on NetworkException catch (e) {
      _errorMessage = e.message;
      _status = ProfileStatus.error;
    } catch (_) {
      _errorMessage = 'No se pudo guardar el perfil.';
      _status = ProfileStatus.error;
    }
    notifyListeners();
    return false;
  }
}
