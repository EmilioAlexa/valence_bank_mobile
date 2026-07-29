enum LocalAuthStatus {
  authenticated,
  cancelled,
  unavailable,
  failed,
}

class LocalAuthResult {
  const LocalAuthResult({
    required this.status,
    required this.message,
  });

  final LocalAuthStatus status;
  final String message;

  bool get isAuthenticated => status == LocalAuthStatus.authenticated;

  factory LocalAuthResult.fromJson(Map<String, dynamic> json) {
    return LocalAuthResult(
      status: LocalAuthStatus.values.byName(json['status'] as String),
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status.name, 'message': message};
  }

  LocalAuthResult copyWith({
    LocalAuthStatus? status,
    String? message,
  }) {
    return LocalAuthResult(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }
}
