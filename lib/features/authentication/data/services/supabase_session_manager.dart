import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valence_mobile/core/exceptions/authentication_required_exception.dart';
import 'package:valence_mobile/core/services/access_token_provider.dart';

class SupabaseSessionManager implements AccessTokenProvider {
  SupabaseSessionManager({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  Future<String>? _refreshInProgress;

  Session? get currentSession => _client.auth.currentSession;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  bool get hasValidSession {
    final session = currentSession;
    return session != null && !session.isExpired;
  }

  Future<bool> restoreSession() async {
    if (currentSession == null) return false;
    try {
      await getAccessToken();
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<String> getAccessToken({bool forceRefresh = false}) async {
    final session = currentSession;
    if (session == null) {
      throw const AuthenticationRequiredException();
    }
    if (!forceRefresh && !session.isExpired) {
      return session.accessToken;
    }

    final activeRefresh = _refreshInProgress;
    if (activeRefresh != null) return activeRefresh;

    final refresh = _refreshAccessToken();
    _refreshInProgress = refresh;
    try {
      return await refresh;
    } finally {
      if (identical(_refreshInProgress, refresh)) {
        _refreshInProgress = null;
      }
    }
  }

  Future<String> _refreshAccessToken() async {
    try {
      final response = await _client.auth.refreshSession();
      final refreshedSession = response.session;
      if (refreshedSession == null) {
        await _client.auth.signOut();
        throw const AuthenticationRequiredException(
          'The session could not be refreshed.',
        );
      }
      return refreshedSession.accessToken;
    } on AuthException {
      await _client.auth.signOut();
      rethrow;
    }
  }
}
