import 'package:valence_mobile/features/deposit/data/dto/deposit_request_dto.dart';
import 'package:valence_mobile/features/deposit/data/services/deposit_data_service.dart';
import 'package:valence_mobile/features/deposit/domain/models/deposit_response.dart';
import 'package:valence_mobile/features/deposit/domain/repositories/deposit_repository.dart';

class ApiDepositRepository implements DepositRepository {
  const ApiDepositRepository({required DepositDataService dataService})
      : _dataService = dataService;

  final DepositDataService _dataService;

  @override
  Future<DepositResponse> deposit({
    required double amount,
    String? description,
  }) async {
    final json = await _dataService.deposit(
      DepositRequestDto(amount: amount, description: description),
    );
    return DepositResponse.fromJson(json);
  }
}
