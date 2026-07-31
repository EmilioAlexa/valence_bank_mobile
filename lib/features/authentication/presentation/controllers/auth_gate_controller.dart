import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';

class AuthGateController extends ChangeNotifier {
  AuthGateController({
    required AuthRepository repository,
    void Function(String? userId)? onSessionChanged,
  })  : _repository = repository,
        _onSessionChanged = onSessionChanged;

  final AuthRepository _repository;
  final void Function(String? userId)? _onSessionChanged;
  StreamSubscription<String?>? _subscription;
  bool _isDisposed = false;

  bool _isResolving = true;
  bool _isAuthenticated = false;

  bool get isResolving => _isResolving;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> initialize() async {
    final restored = await _repository.restoreSession();
    if (_isDisposed) return;
    _subscription =
        _repository.sessionIdentityChanges.listen(_updateSessionIdentity);
    _updateSessionIdentity(restored ? _repository.currentUserId : null);
  }

  void _updateSessionIdentity(String? userId) {
    if (_isDisposed) return;
    _onSessionChanged?.call(userId);
    _isAuthenticated = userId != null;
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
