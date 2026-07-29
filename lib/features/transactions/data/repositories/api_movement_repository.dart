import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';

class ApiMovementRepository implements MovementRepository {
  ApiMovementRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  @override
  Future<List<Transaction>> getMovements(PageRequest pageRequest) async {
    final json = await _apiService.getList(
      ApiRoutes.movements,
      queryParameters: pageRequest.toQueryParameters(),
    );
    return json
        .cast<Map<String, dynamic>>()
        .map(Transaction.fromJson)
        .toList(growable: false);
  }
}
