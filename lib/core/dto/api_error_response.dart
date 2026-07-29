class ApiErrorResponse {
  const ApiErrorResponse({required this.error, this.details});

  final String error;
  final Object? details;

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) {
    return ApiErrorResponse(
      error: json['error'] as String,
      details: json['details'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'error': error,
      if (details != null) 'details': details,
    };
  }

  ApiErrorResponse copyWith({
    String? error,
    Object? details = _unset,
  }) {
    return ApiErrorResponse(
      error: error ?? this.error,
      details: identical(details, _unset) ? this.details : details,
    );
  }
}

const _unset = Object();
