import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_file.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_source.dart';
import 'package:valence_mobile/features/profile/data/services/profile_photo_picker_service.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/update_account_name.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/update_profile_photo.dart';

class ProfileController extends ChangeNotifier {
  ProfileController({
    required GetMyAccount getMyAccount,
    required UpdateAccountName updateAccountName,
    required UpdateProfilePhoto updateProfilePhoto,
    required ProfilePhotoPickerService profilePhotoPickerService,
  })  : _getMyAccount = getMyAccount,
        _updateAccountName = updateAccountName,
        _updateProfilePhoto = updateProfilePhoto,
        _profilePhotoPickerService = profilePhotoPickerService;

  final GetMyAccount _getMyAccount;
  final UpdateAccountName _updateAccountName;
  final UpdateProfilePhoto _updateProfilePhoto;
  final ProfilePhotoPickerService _profilePhotoPickerService;

  Account? _account;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  bool _isDisposed = false;
  Future<void>? _loadInProgress;

  Account? get account => _account;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isUploadingPhoto => _isUploadingPhoto;

  void replaceAccount(Account account) {
    if (_isDisposed) return;
    _account = account;
    _errorMessage = null;
    _notify();
  }

  Future<void> initialize() async {
    await load();
    if (_isDisposed) return;
    try {
      final recovered = await _profilePhotoPickerService.recoverLostImage();
      if (recovered != null) await _uploadPhoto(recovered);
    } catch (_) {
      // A failed recovery must not prevent the profile from loading.
    }
  }

  Future<void> load({bool force = false}) {
    if (!force && _account != null) return Future<void>.value();
    final active = _loadInProgress;
    if (active != null) return active;
    final request = _load();
    _loadInProgress = request;
    return request.whenComplete(() {
      if (identical(_loadInProgress, request)) {
        _loadInProgress = null;
      }
    });
  }

  Future<void> _load() async {
    _isLoading = true;
    _errorMessage = null;
    _notify();
    try {
      _account = await _getMyAccount();
    } on ApiException catch (error) {
      _errorMessage = _messageFor(error);
    } catch (_) {
      _errorMessage = 'No fue posible cargar el perfil.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> updateName(String name) async {
    final normalized = name.trim();
    if (_isSaving) return false;
    if (normalized.length < 3 || normalized.length > 40) {
      _errorMessage = 'El nombre debe tener entre 3 y 40 caracteres.';
      _notify();
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    _notify();
    try {
      _account = await _updateAccountName(normalized);
      return true;
    } on ApiException catch (error) {
      _errorMessage = _messageFor(error);
      return false;
    } catch (_) {
      _errorMessage = 'No fue posible actualizar el perfil.';
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<bool> pickAndUploadPhoto(ProfilePhotoSource source) async {
    if (_isUploadingPhoto) return false;
    _errorMessage = null;
    try {
      final photo = await _profilePhotoPickerService.pick(source);
      if (photo == null) return false;
      return _uploadPhoto(photo);
    } on FormatException catch (error) {
      _errorMessage = error.message;
      _notify();
      return false;
    } catch (_) {
      _errorMessage = 'The profile photo could not be selected.';
      _notify();
      return false;
    }
  }

  Future<bool> _uploadPhoto(ProfilePhotoFile photo) async {
    if (_isUploadingPhoto) return false;
    _isUploadingPhoto = true;
    _errorMessage = null;
    _notify();
    try {
      _account = await _updateProfilePhoto(photo);
      return true;
    } on ApiException catch (error) {
      _errorMessage = _messageFor(error);
      return false;
    } catch (_) {
      _errorMessage = 'The profile photo could not be uploaded.';
      return false;
    } finally {
      _isUploadingPhoto = false;
      _notify();
    }
  }

  String _messageFor(ApiException error) {
    if (error.statusCode == 401) {
      return 'Tu sesión expiró. Inicia sesión nuevamente.';
    }
    if (error.statusCode == 404) {
      return 'No se encontró la cuenta.';
    }
    return error.message;
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
