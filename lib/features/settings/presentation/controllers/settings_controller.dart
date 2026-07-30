import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/services/app_info_service.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:valence_mobile/features/settings/domain/use_cases/sign_out.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({
    required AuthRepository repository,
    required AppInfoService appInfoService,
  })  : _signOut = SignOut(repository),
        _appInfoService = appInfoService;

  final SignOut _signOut;
  final AppInfoService _appInfoService;

  bool _isSigningOut = false;
  bool _isDisposed = false;
  String? _version;
  bool get isSigningOut => _isSigningOut;
  String? get version => _version;

  Future<void> loadVersion() async {
    try {
      _version = await _appInfoService.getVersionLabel();
      _notify();
    } catch (_) {
      // Version is supplementary; settings remain usable if unavailable.
    }
  }

  Future<void> signOut() async {
    _isSigningOut = true;
    _notify();
    try {
      await _signOut();
    } finally {
      _isSigningOut = false;
      _notify();
    }
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
