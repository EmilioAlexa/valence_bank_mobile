import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';

class CardDataService {
  const CardDataService({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  Future<Map<String, dynamic>> getMyCard() {
    return _apiService.get(ApiRoutes.card);
  }
}
