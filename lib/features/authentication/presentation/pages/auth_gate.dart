import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/features/authentication/presentation/controllers/auth_gate_controller.dart';
import 'package:valence_mobile/features/authentication/presentation/pages/login_page.dart';
import 'package:valence_mobile/features/dashboard/presentation/pages/dashboard_shell.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthGateController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AuthGateController(
      repository: AppDependencies.authRepository,
      onSessionChanged: AppDependencies.resetUserScopedState,
    )..initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isResolving) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return _controller.isAuthenticated
            ? const DashboardShell()
            : const LoginPage();
      },
    );
  }
}
