import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:valence_mobile/core/dto/api_error_response.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';

extension HttpResponseExtensions on http.Response {
  Object? requireJson() => _requireSuccessBody();

  Map<String, dynamic> requireJsonObject() {
    final value = _requireSuccessBody();
    if (value is Map<String, dynamic>) return value;
    throw ApiException(
      message: 'The server returned an invalid object response.',
      statusCode: statusCode,
    );
  }

  List<dynamic> requireJsonList() {
    final value = _requireSuccessBody();
    if (value is List<dynamic>) return value;
    throw ApiException(
      message: 'The server returned an invalid list response.',
      statusCode: statusCode,
    );
  }

  Object? _requireSuccessBody() {
    final Object? decoded = body.isEmpty ? null : jsonDecode(body);
    if (statusCode >= 200 && statusCode < 300) return decoded;

    final error = decoded is Map<String, dynamic>
        ? ApiErrorResponse.fromJson(decoded)
        : const ApiErrorResponse(error: 'Unexpected server error.');
    throw ApiException(
      message: error.error,
      statusCode: statusCode,
      details: error.details,
    );
  }
}
