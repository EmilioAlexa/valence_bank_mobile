import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The outcome of a Google sign-in attempt.
enum GoogleSignInStatus { authenticated, cancelled }

/// A user-safe error raised when authentication cannot be completed.
class AuthSignInException implements Exception {
  const AuthSignInException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// The single entry point for all authentication operations in the app.
/// Supabase owns persistence and refresh of the resulting session.
class AuthService {
  AuthService({
    SupabaseClient? client,
    GoogleSignIn? googleSignIn,
  })  : _client = client ?? Supabase.instance.client,
        _googleSignIn = googleSignIn ?? _createGoogleSignIn();

  final SupabaseClient _client;
  final GoogleSignIn _googleSignIn;

  Session? get currentSession => _client.auth.currentSession;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<GoogleSignInStatus> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return GoogleSignInStatus.cancelled;

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;
      if (idToken == null || idToken.isEmpty || accessToken == null) {
        throw const AuthSignInException(
          'Google no devolvió las credenciales necesarias. Inténtalo de nuevo.',
        );
      }

      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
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
    final webClientId = _environmentValue('GOOGLE_WEB_CLIENT_ID');
    final iosClientId = _environmentValue('GOOGLE_IOS_CLIENT_ID');

    return GoogleSignIn(
      // Web requires its OAuth client ID. On iOS it is optional when the
      // GoogleService-Info.plist is configured, but can be supplied via .env.
      clientId: kIsWeb ? webClientId : (Platform.isIOS ? iosClientId : null),
      // Android/iOS need the web OAuth client ID as the token audience.
      serverClientId: kIsWeb ? null : webClientId,
    );
  }

  static String? _environmentValue(String key) {
    final value = dotenv.env[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}
