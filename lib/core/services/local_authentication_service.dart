import 'package:local_auth/local_auth.dart';
import 'package:valence_mobile/core/models/local_auth_result.dart';

class LocalAuthenticationService {
  LocalAuthenticationService({LocalAuthentication? authentication})
      : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;
  Future<LocalAuthResult>? _authenticationInProgress;

  Future<LocalAuthResult> authorizeSensitiveOperation() {
    final active = _authenticationInProgress;
    if (active != null) return active;
    final request = _authorize();
    _authenticationInProgress = request;
    return request.whenComplete(() {
      if (identical(_authenticationInProgress, request)) {
        _authenticationInProgress = null;
      }
    });
  }

  Future<LocalAuthResult> _authorize() async {
    try {
      final supportsBiometrics = await _authentication.canCheckBiometrics;
      final supportsDeviceAuthentication =
          await _authentication.isDeviceSupported();
      final enrolledBiometrics = supportsBiometrics
          ? await _authentication.getAvailableBiometrics()
          : const <BiometricType>[];

      if (!supportsDeviceAuthentication &&
          (!supportsBiometrics || enrolledBiometrics.isEmpty)) {
        return const LocalAuthResult(
          status: LocalAuthStatus.unavailable,
          message:
              'This device has no biometric or secure device authentication '
              'available. The operation was not sent.',
        );
      }

      final authenticated = await _authentication.authenticate(
        localizedReason: 'Confirm this banking operation',
        biometricOnly: false,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );
      return authenticated
          ? const LocalAuthResult(
              status: LocalAuthStatus.authenticated,
              message: 'Identity confirmed.',
            )
          : const LocalAuthResult(
              status: LocalAuthStatus.cancelled,
              message: 'Authentication was cancelled or not recognized. '
                  'The operation was not sent.',
            );
    } on LocalAuthException catch (error) {
      return LocalAuthResult(
        status: LocalAuthStatus.failed,
        message: _messageFor(error.code),
      );
    } catch (_) {
      return const LocalAuthResult(
        status: LocalAuthStatus.failed,
        message: 'Device authentication could not be completed. '
            'The operation was not sent.',
      );
    }
  }

  String _messageFor(LocalAuthExceptionCode code) {
    return switch (code) {
      LocalAuthExceptionCode.noBiometricHardware =>
        'This device has no biometric hardware. The operation was not sent.',
      LocalAuthExceptionCode.noBiometricsEnrolled =>
        'No biometrics are registered on this device. Configure device '
            'authentication before trying again.',
      LocalAuthExceptionCode.biometricLockout ||
      LocalAuthExceptionCode.temporaryLockout =>
        'Device authentication is temporarily locked. Try again later.',
      _ => 'Device authentication failed. The operation was not sent.',
    };
  }
}
