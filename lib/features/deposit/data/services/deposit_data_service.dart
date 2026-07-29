import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/deposit/data/dto/deposit_request_dto.dart';

class DepositDataService {
  const DepositDataService({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  Future<Map<String, dynamic>> deposit(DepositRequestDto request) {
    return _apiService.post(
      ApiRoutes.deposit,
      body: request.toJson(),
    );
  }
}
