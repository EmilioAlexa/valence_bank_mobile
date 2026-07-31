import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../domain/nearby_location.dart';

typedef AccessTokenProvider = Future<String?> Function();

class LocationRepository {
  LocationRepository({required this.accessTokenProvider});

  final AccessTokenProvider accessTokenProvider;

  Future<List<NearbyLocation>> getNearbyLocations({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? type,
  }) async {
    final token = await accessTokenProvider();

    if (token == null || token.isEmpty) {
      throw Exception('No hay una sesión activa.');
    }

    final baseUrl = dotenv.env['API_BASE_URL'];

    if (baseUrl == null || baseUrl.isEmpty) {
      throw Exception('API_BASE_URL no está configurada.');
    }

    final uri = Uri.parse('$baseUrl/locations/nearby').replace(
      queryParameters: {
        'lat': latitude.toString(),
        'lng': longitude.toString(),
        'radius': radiusKm.toString(),

        // Si type es null, backend devuelve tanto ATM como sucursales.
        if (type != null) 'type': type,
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        throw Exception(
          body['error'] ?? 'No se pudieron cargar las ubicaciones.',
        );
      } catch (_) {
        throw Exception(
          'Error ${response.statusCode} al consultar las ubicaciones.',
        );
      }
    }

    final data = jsonDecode(response.body) as List<dynamic>;

    return data
        .map((item) => NearbyLocation.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
