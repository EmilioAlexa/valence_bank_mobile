import 'package:valence_mobile/core/models/pdf_movement_row.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/services/movement_classifier.dart';

abstract final class MovementReportMapper {
  static PdfMovementRow toRow(Transaction transaction) {
    return PdfMovementRow(
      title: MovementClassifier.label(transaction),
      amount: transaction.amount,
      description: transaction.description,
      occurredAt: transaction.createdAt,
      status: transaction.status,
    );
  }
}
