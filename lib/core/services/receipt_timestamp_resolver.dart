import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';

abstract final class ReceiptTimestampResolver {
  static DateTime? fromMovements({
    required String operationReference,
    required List<Transaction> movements,
  }) {
    for (final movement in movements) {
      if (movement.internalId == operationReference) {
        return movement.createdAt;
      }
    }
    return null;
  }
}
