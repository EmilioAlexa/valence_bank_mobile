import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valence_mobile/core/constants/environment_constants.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/extensions/http_response_extensions.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _client.get(
      _uri(path, queryParameters),
      headers: _headers(),
    );
    return response.requireJsonObject();
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _client.get(
      _uri(path, queryParameters),
      headers: _headers(),
    );
    return response.requireJsonList();
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client.post(
      _uri(path),
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return response.requireJsonObject();
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client.patch(
      _uri(path),
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return response.requireJsonObject();
  }

  Uri _uri(String path, [Map<String, dynamic>? queryParameters]) {
    final baseUrl = EnvironmentConstants.apiBaseUrl;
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

  Map<String, String> _headers() {
    final accessToken = Supabase.instance.client.auth.currentSession?.accessToken;
    return {
      'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  void dispose() => _client.close();
}
