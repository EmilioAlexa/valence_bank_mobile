import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/features/authentication/presentation/pages/auth_gate.dart';
import 'package:valence_mobile/features/splash/domain/models/splash_state.dart';
import 'package:valence_mobile/features/splash/presentation/controllers/splash_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  late final SplashController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SplashController(
      delayService: AppDependencies.splashDelayService,
    )..addListener(_onStateChanged);
    _controller.initialize();
  }

  void _onStateChanged() {
    if (!mounted || _controller.state != SplashState.ready) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthGate()),
    );
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onStateChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1668C6),
      body: Center(
        child: Lottie.asset(
          'assets/images/splashscreenlogo.json',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
