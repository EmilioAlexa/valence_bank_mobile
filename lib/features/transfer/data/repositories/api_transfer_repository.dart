import 'package:valence_mobile/features/transfer/data/dto/transfer_request_dto.dart';
import 'package:valence_mobile/features/transfer/data/services/transfer_data_service.dart';
import 'package:valence_mobile/features/transfer/domain/models/transfer_response.dart';
import 'package:valence_mobile/features/transfer/domain/repositories/transfer_repository.dart';

class ApiTransferRepository implements TransferRepository {
  ApiTransferRepository({required TransferDataService dataService})
      : _dataService = dataService;

  final TransferDataService _dataService;

  @override
  Future<TransferResponse> transfer({
    required String toAccountId,
    required double amount,
    String? description,
  }) async {
    final request = TransferRequestDto(
      toAccountId: toAccountId,
      amount: amount,
      description: description,
    );
    final json = await _dataService.transfer(request);
    return TransferResponse.fromJson(json);
  }
}
