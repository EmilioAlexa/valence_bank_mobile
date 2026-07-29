import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class EnvironmentConstants {
  static String get apiBaseUrl => dotenv.env['API_BASE_URL']?.trim() ?? '';

  static String? optional(String key) {
    final value = dotenv.env[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}
