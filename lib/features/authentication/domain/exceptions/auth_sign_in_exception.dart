class AuthSignInException implements Exception {
  const AuthSignInException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
