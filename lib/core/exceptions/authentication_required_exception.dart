class AuthenticationRequiredException implements Exception {
  const AuthenticationRequiredException([
    this.message = 'An authenticated session is required.',
  ]);

  final String message;

  @override
  String toString() => message;
}
