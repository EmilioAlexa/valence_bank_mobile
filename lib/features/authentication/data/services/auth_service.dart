import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valence_mobile/core/constants/environment_constants.dart';
import 'package:valence_mobile/features/authentication/data/services/supabase_session_manager.dart';
import 'package:valence_mobile/features/authentication/domain/exceptions/auth_sign_in_exception.dart';
import 'package:valence_mobile/features/authentication/domain/models/auth_status.dart';

class AuthService {
  AuthService({
    SupabaseClient? client,
    GoogleSignIn? googleSignIn,
    SupabaseSessionManager? sessionManager,
  })  : _client = client ?? Supabase.instance.client,
        _sessionManager = sessionManager ?? SupabaseSessionManager(client: client),
        _googleSignIn = googleSignIn ?? _createGoogleSignIn();

  final SupabaseClient _client;
  final SupabaseSessionManager _sessionManager;
  final GoogleSignIn _googleSignIn;

  Session? get currentSession => _sessionManager.currentSession;

  Stream<AuthState> get authStateChanges => _sessionManager.authStateChanges;

  bool get hasValidSession => _sessionManager.hasValidSession;

  Future<bool> restoreSession() => _sessionManager.restoreSession();

  Future<GoogleSignInStatus> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return GoogleSignInStatus.cancelled;

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final googleAccessToken = googleAuth.accessToken;
      if (idToken == null ||
          idToken.isEmpty ||
          googleAccessToken == null) {
        throw const AuthSignInException(
          'Google no devolvió las credenciales necesarias. Inténtalo de nuevo.',
        );
      }

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: googleAccessToken,
      );
      return GoogleSignInStatus.authenticated;
    } on AuthSignInException {
      rethrow;
    } on AuthException catch (error) {
      throw AuthSignInException(
        'No pudimos iniciar sesión con Google. Verifica la configuración e inténtalo de nuevo.',
        error,
      );
    } on PlatformException catch (error) {
      throw AuthSignInException(
        'No fue posible abrir Google Sign-In. Inténtalo de nuevo.',
        error,
      );
    } on SocketException catch (error) {
      throw AuthSignInException(
        'Revisa tu conexión a internet e inténtalo de nuevo.',
        error,
      );
    } on TimeoutException catch (error) {
      throw AuthSignInException(
        'La conexión tardó demasiado. Inténtalo de nuevo.',
        error,
      );
    } catch (error) {
      throw AuthSignInException(
        'Ocurrió un error inesperado al iniciar sesión. Inténtalo de nuevo.',
        error,
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } finally {
      await _client.auth.signOut();
    }
  }

  static GoogleSignIn _createGoogleSignIn() {
    final webClientId =
        EnvironmentConstants.optional('GOOGLE_WEB_CLIENT_ID');
    final iosClientId =
        EnvironmentConstants.optional('GOOGLE_IOS_CLIENT_ID');

    return GoogleSignIn(
      // Web requires its OAuth client ID. On iOS it is optional when the
      // GoogleService-Info.plist is configured, but can be supplied via .env.
      clientId: kIsWeb ? webClientId : (Platform.isIOS ? iosClientId : null),
      // Android/iOS need the web OAuth client ID as the token audience.
      serverClientId: kIsWeb ? null : webClientId,
    );
  }

}
