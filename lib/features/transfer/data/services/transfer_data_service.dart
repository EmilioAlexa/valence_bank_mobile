import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/transfer/data/dto/transfer_request_dto.dart';

class TransferDataService {
  const TransferDataService({required ApiService apiService})
      : _apiService = apiService;

  final ApiService _apiService;

  Future<Map<String, dynamic>> transfer(TransferRequestDto request) {
    return _apiService.post(
      ApiRoutes.transfer,
      body: request.toJson(),
    );
  }
}
