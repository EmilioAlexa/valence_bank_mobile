import 'package:valence_mobile/features/withdrawal/data/dto/withdrawal_request_dto.dart';
import 'package:valence_mobile/features/withdrawal/data/services/withdrawal_data_service.dart';
import 'package:valence_mobile/features/withdrawal/domain/models/withdrawal_response.dart';
import 'package:valence_mobile/features/withdrawal/domain/repositories/withdrawal_repository.dart';

class ApiWithdrawalRepository implements WithdrawalRepository {
  const ApiWithdrawalRepository({
    required WithdrawalDataService dataService,
  }) : _dataService = dataService;

  final WithdrawalDataService _dataService;

  @override
  Future<WithdrawalResponse> withdraw({
    required double amount,
    String? description,
  }) async {
    final json = await _dataService.withdraw(
      WithdrawalRequestDto(
        amount: amount,
        description: description,
      ),
    );
    return WithdrawalResponse.fromJson(json);
  }
}
