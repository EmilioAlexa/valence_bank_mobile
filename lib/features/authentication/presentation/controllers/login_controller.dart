import 'package:flutter/foundation.dart';
import 'package:valence_mobile/features/authentication/domain/exceptions/auth_sign_in_exception.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';

class LoginController extends ChangeNotifier {
  LoginController({required AuthRepository repository})
      : _repository = repository;

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.signInWithGoogle();
    } on AuthSignInException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'No pudimos iniciar sesión. Inténtalo de nuevo.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() => _errorMessage = null;
}
