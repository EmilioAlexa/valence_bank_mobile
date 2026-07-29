import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';

abstract interface class MovementRepository implements Repository {
  Future<List<Transaction>> getMovements(PageRequest pageRequest);
}
