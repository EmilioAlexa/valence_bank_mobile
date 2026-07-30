import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:valence_mobile/core/constants/environment_constants.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/extensions/http_response_extensions.dart';
import 'package:valence_mobile/core/services/access_token_provider.dart';

class ApiService {
  ApiService({
    required AccessTokenProvider tokenProvider,
    http.Client? client,
    String? baseUrl,
  })  : _tokenProvider = tokenProvider,
        _client = client ?? http.Client(),
        _baseUrl = baseUrl;

  final AccessTokenProvider _tokenProvider;
  final http.Client _client;
  final String? _baseUrl;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool authenticated = true,
  }) async {
    final uri = _uri(path, queryParameters);
    final response = await _send(
      (headers) => _client.get(uri, headers: headers),
      authenticated: authenticated,
      method: 'GET',
      path: path,
    );
    return response.requireJsonObject();
  }

  Future<Object?> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool authenticated = true,
  }) async {
    final uri = _uri(path, queryParameters);
    final response = await _send(
      (headers) => _client.get(uri, headers: headers),
      authenticated: authenticated,
      method: 'GET',
      path: path,
    );
    return response.requireJson();
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool authenticated = true,
  }) async {
    final uri = _uri(path, queryParameters);
    final response = await _send(
      (headers) => _client.get(uri, headers: headers),
      authenticated: authenticated,
      method: 'GET',
      path: path,
    );
    return response.requireJsonList();
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final encodedBody = body == null ? null : jsonEncode(body);
    final response = await _send(
      (headers) => _client.post(
        _uri(path),
        headers: headers,
        body: encodedBody,
      ),
      authenticated: authenticated,
      method: 'POST',
      path: path,
    );
    return response.requireJsonObject();
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final encodedBody = body == null ? null : jsonEncode(body);
    final response = await _send(
      (headers) => _client.patch(
        _uri(path),
        headers: headers,
        body: encodedBody,
      ),
      authenticated: authenticated,
      method: 'PATCH',
      path: path,
    );
    return response.requireJsonObject();
  }

  Future<Map<String, dynamic>> patchMultipart(
    String path, {
    Map<String, String> fields = const {},
    required String fileField,
    required List<int> fileBytes,
    required String fileName,
    required String mediaType,
    bool authenticated = true,
  }) async {
    final response = await _send(
      (headers) async {
        final request = http.MultipartRequest('PATCH', _uri(path))
          ..headers.addAll(headers)
          ..fields.addAll(fields)
          ..files.add(
            http.MultipartFile.fromBytes(
              fileField,
              fileBytes,
              filename: fileName,
              contentType: MediaType.parse(mediaType),
            ),
          );
        request.headers.remove('Content-Type');
        return http.Response.fromStream(await _client.send(request));
      },
      authenticated: authenticated,
      method: 'PATCH',
      path: path,
    );
    return response.requireJsonObject();
  }

  Future<http.Response> _send(
    Future<http.Response> Function(Map<String, String> headers) request, {
    required bool authenticated,
    required String method,
    required String path,
  }) async {
    var headers = await _headers(authenticated: authenticated);
    var response = await request(headers);
    _debugLogResponse(
      method: method,
      path: path,
      response: response,
      hasAuthorization: headers.containsKey('Authorization'),
    );

    if (authenticated && response.statusCode == 401) {
      headers = await _headers(
        authenticated: true,
        forceRefresh: true,
      );
      response = await request(headers);
      _debugLogResponse(
        method: method,
        path: path,
        response: response,
        hasAuthorization: headers.containsKey('Authorization'),
        isRetry: true,
      );
    }
    return response;
  }

  void _debugLogResponse({
    required String method,
    required String path,
    required http.Response response,
    required bool hasAuthorization,
    bool isRetry = false,
  }) {
    if (!kDebugMode) return;
    String? backendMessage;
    var structure = 'empty';
    try {
      final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      structure = switch (decoded) {
        Map<String, dynamic>() => 'object',
        List<dynamic>() => 'array',
        null => 'empty',
        _ => 'scalar',
      };
    } on FormatException {
      structure = 'invalid-json';
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final error = decoded['error'];
          if (error is String) backendMessage = error;
        }
      } on FormatException {
        backendMessage = 'Non-JSON error response';
      }
    }
    debugPrint(
      '[ApiService] $method $path status=${response.statusCode} '
      'authorization=$hasAuthorization structure=$structure retry=$isRetry'
      '${backendMessage == null ? '' : ' message=$backendMessage'}',
    );
  }

  Future<Map<String, String>> _headers({
    required bool authenticated,
    bool forceRefresh = false,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await _tokenProvider.getAccessToken(
        forceRefresh: forceRefresh,
      );
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? queryParameters]) {
    final baseUrl = _baseUrl ?? EnvironmentConstants.apiBaseUrl;
    if (baseUrl.isEmpty) {
      throw const ApiException(message: 'API_BASE_URL is not configured.');
    }
    final uri = Uri.parse('$baseUrl$path');
    if (queryParameters == null) return uri;
    return uri.replace(
      queryParameters: queryParameters.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  void dispose() => _client.close();
}
