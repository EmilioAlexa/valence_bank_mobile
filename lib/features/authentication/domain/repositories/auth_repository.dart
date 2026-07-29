import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/authentication/domain/models/auth_status.dart';

abstract interface class AuthRepository implements Repository {
  bool get isAuthenticated;

  Stream<bool> get authenticationChanges;

  Future<bool> restoreSession();

  Future<GoogleSignInStatus> signInWithGoogle();

  Future<void> signOut();
}
