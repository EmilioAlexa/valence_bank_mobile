import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:valence_mobile/features/authentication/presentation/pages/auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
  
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AuthGate()),
      );
    });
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