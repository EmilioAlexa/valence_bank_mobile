import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared HTTP foundation for future Node.js endpoints.
/// It does not invoke any endpoint until a feature explicitly calls it.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  String get _baseUrl => dotenv.env['API_BASE_URL'] ?? '';

  Future<http.Response> get(String path) {
    return _client.get(_uri(path), headers: _headers());
  }

  Future<http.Response> post(String path, {Object? body}) {
    return _client.post(
      _uri(path),
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
  }

  Uri _uri(String path) {
    if (_baseUrl.isEmpty) {
      throw StateError('API_BASE_URL is not configured.');
    }
    return Uri.parse('$_baseUrl$path');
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
