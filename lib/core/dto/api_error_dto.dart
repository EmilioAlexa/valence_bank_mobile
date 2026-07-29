class ApiErrorDto {
  const ApiErrorDto({required this.message, this.details});

  final String message;
  final Object? details;

  factory ApiErrorDto.fromJson(Map<String, dynamic> json) {
    return ApiErrorDto(
      message: json['error'] as String? ?? 'Unexpected server error.',
      details: json['details'],
    );
  }
}
