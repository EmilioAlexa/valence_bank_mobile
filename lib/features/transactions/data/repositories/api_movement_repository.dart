import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/features/transactions/data/dto/transaction_dto.dart';
import 'package:valence_mobile/features/transactions/data/services/movement_data_service.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';

class ApiMovementRepository implements MovementRepository {
  ApiMovementRepository({required MovementDataService dataService})
      : _dataService = dataService;

  final MovementDataService _dataService;

  @override
  Future<List<Transaction>> getMovements(PageRequest pageRequest) async {
    final json = await _dataService.getMovements(pageRequest);
    return json
        .cast<Map<String, dynamic>>()
        .map(TransactionDto.fromJson)
        .map((dto) => dto.toDomain())
        .toList(growable: false);
  }
}
