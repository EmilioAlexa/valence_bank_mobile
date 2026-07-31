import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';

abstract final class MovementClassifier {
  static String label(Transaction transaction) {
    return switch (transaction.type) {
      MovementType.deposit => 'Deposit',
      MovementType.withdrawal => 'Withdrawal',
      MovementType.transfer => switch (transaction.transferDirection) {
          TransferDirection.incoming => 'Incoming transfer',
          TransferDirection.outgoing => 'Outgoing transfer',
          TransferDirection.none => 'Transfer',
        },
      MovementType.unknown => 'Movement',
    };
  }
}
