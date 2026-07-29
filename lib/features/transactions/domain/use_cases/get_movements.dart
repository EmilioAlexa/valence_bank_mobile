import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';

class GetMovements {
  const GetMovements(this._repository);

  final MovementRepository _repository;

  Future<List<Transaction>> call(PageRequest request) {
    return _repository.getMovements(request);
  }
}
