import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';

class AuthGateController extends ChangeNotifier {
  AuthGateController({required AuthRepository repository})
      : _repository = repository;

  final AuthRepository _repository;
  StreamSubscription<bool>? _subscription;
  bool _isDisposed = false;

  bool _isResolving = true;
  bool _isAuthenticated = false;

  bool get isResolving => _isResolving;
  bool get isAuthenticated => _isAuthenticated;

  void initialize() {
    _subscription = _repository.authenticationChanges.listen(_updateSession);
    Future<void>.delayed(Duration.zero, () {
      if (_isDisposed || !_isResolving) return;
      _updateSession(_repository.isAuthenticated);
    });
  }

  void _updateSession(bool isAuthenticated) {
    if (_isDisposed) return;
    _isAuthenticated = isAuthenticated;
    _isResolving = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
