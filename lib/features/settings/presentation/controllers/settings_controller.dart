import 'package:flutter/foundation.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:valence_mobile/features/settings/domain/use_cases/sign_out.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({required AuthRepository repository})
      : _signOut = SignOut(repository);

  final SignOut _signOut;

  bool _isSigningOut = false;
  bool get isSigningOut => _isSigningOut;

  Future<void> signOut() async {
    _isSigningOut = true;
    notifyListeners();
    try {
      await _signOut();
    } finally {
      _isSigningOut = false;
      notifyListeners();
    }
  }
}
