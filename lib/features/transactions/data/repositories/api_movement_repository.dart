import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/transactions/data/dto/movement_dto.dart';
import 'package:valence_mobile/features/transactions/domain/models/movement.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';

class ApiMovementRepository implements MovementRepository {
  ApiMovementRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  @override
  Future<List<Movement>> getMovements(PageRequest pageRequest) async {
    final json = await _apiService.getList(
      ApiRoutes.movements,
      queryParameters: pageRequest.toQueryParameters(),
    );
    return json
        .cast<Map<String, dynamic>>()
        .map((json) => MovementDto.fromJson(json).toDomain())
        .toList(growable: false);
  }
}
