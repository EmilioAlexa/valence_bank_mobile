import 'dart:async';
import 'package:valence_mobile/features/splash/domain/services/splash_delay.dart';

class SplashDelayService implements SplashDelay {
  const SplashDelayService();

  @override
  Future<void> wait() => Future<void>.delayed(const Duration(seconds: 3));
}
