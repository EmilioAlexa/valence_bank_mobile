import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/services/api_service.dart';

class MovementDataService {
  const MovementDataService({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  Future<List<dynamic>> getMovements(PageRequest pageRequest) {
    return _apiService.getList(
      ApiRoutes.movements,
      queryParameters: pageRequest.toQueryParameters(),
    );
  }
}
