import 'package:valence_mobile/features/authentication/data/services/auth_service.dart';
import 'package:valence_mobile/features/authentication/domain/models/auth_status.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({AuthService? service})
      : _service = service ?? AuthService();

  final AuthService _service;

  @override
  bool get isAuthenticated => _service.currentSession != null;

  @override
  Stream<bool> get authenticationChanges {
    return _service.authStateChanges.map((state) => state.session != null);
  }

  @override
  Future<GoogleSignInStatus> signInWithGoogle() {
    return _service.signInWithGoogle();
  }

  @override
  Future<void> signOut() => _service.signOut();
}
