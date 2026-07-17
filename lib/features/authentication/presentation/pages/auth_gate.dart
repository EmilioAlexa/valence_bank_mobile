import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valence_mobile/features/authentication/auth_service.dart';
import 'package:valence_mobile/features/authentication/presentation/pages/login_page.dart';
import 'package:valence_mobile/features/dashboard/presentation/pages/dashboard_shell.dart';

/// Restores the Supabase-managed session without adding a new application route.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  late final StreamSubscription<AuthState> _authSubscription;
  Session? _session;
  bool _isResolvingInitialSession = true;

  @override
  void initState() {
    super.initState();
    _authSubscription = _authService.authStateChanges.listen(
      (state) {
        if (mounted) {
          setState(() {
            _session = state.session;
            _isResolvingInitialSession = false;
          });
        }
      },
    );
    _resolveInitialSession();
  }

  Future<void> _resolveInitialSession() async {
    // Supabase restores persisted storage during initialization. Yielding one
    // event turn lets its INITIAL_SESSION event win before LoginPage is built.
    await Future<void>.delayed(Duration.zero);
    if (!mounted || !_isResolvingInitialSession) return;
    setState(() {
      _session = _authService.currentSession;
      _isResolvingInitialSession = false;
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isResolvingInitialSession) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return _session == null ? const LoginPage() : const DashboardShell();
  }
}
