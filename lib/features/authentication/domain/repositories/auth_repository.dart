import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/authentication/domain/models/auth_status.dart';

abstract interface class AuthRepository implements Repository {
  bool get isAuthenticated;
  String? get currentUserId;

  Stream<bool> get authenticationChanges;
  Stream<String?> get sessionIdentityChanges;

  Future<bool> restoreSession();

  Future<GoogleSignInStatus> signInWithGoogle();

  Future<void> signOut();
}
