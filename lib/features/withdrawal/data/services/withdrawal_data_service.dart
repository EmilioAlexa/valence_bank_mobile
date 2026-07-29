import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/withdrawal/data/dto/withdrawal_request_dto.dart';

class WithdrawalDataService {
  const WithdrawalDataService({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  Future<Map<String, dynamic>> withdraw(WithdrawalRequestDto request) {
    return _apiService.post(
      ApiRoutes.withdrawal,
      body: request.toJson(),
    );
  }
}
