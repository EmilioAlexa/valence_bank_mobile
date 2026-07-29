import 'package:flutter/foundation.dart';
import 'package:valence_mobile/features/splash/domain/models/splash_state.dart';
import 'package:valence_mobile/features/splash/domain/services/splash_delay.dart';

class SplashController extends ChangeNotifier {
  SplashController({required SplashDelay delayService})
      : _delayService = delayService;

  final SplashDelay _delayService;

  SplashState _state = SplashState.waiting;
  bool _isDisposed = false;
  SplashState get state => _state;

  Future<void> initialize() async {
    await _delayService.wait();
    if (_isDisposed) return;
    _state = SplashState.ready;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
