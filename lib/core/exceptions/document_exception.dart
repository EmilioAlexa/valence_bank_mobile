class DocumentException implements Exception {
  const DocumentException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
