import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/transfer/data/dto/transfer_request_dto.dart';
import 'package:valence_mobile/features/transfer/data/dto/transfer_response_dto.dart';
import 'package:valence_mobile/features/transfer/domain/models/transfer_result.dart';
import 'package:valence_mobile/features/transfer/domain/repositories/transfer_repository.dart';

class ApiTransferRepository implements TransferRepository {
  ApiTransferRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  @override
  Future<TransferResult> transfer({
    required String toAccountId,
    required double amount,
    String? description,
  }) async {
    final request = TransferRequestDto(
      toAccountId: toAccountId,
      amount: amount,
      description: description,
    );
    final json = await _apiService.post(
      ApiRoutes.transfer,
      body: request.toJson(),
    );
    return TransferResponseDto.fromJson(json).toDomain();
  }
}
