import 'package:valence_mobile/features/transfer/domain/models/transfer_response.dart';
import 'package:valence_mobile/features/transfer/domain/repositories/transfer_repository.dart';

class CreateTransfer {
  const CreateTransfer(this._repository);

  final TransferRepository _repository;

  Future<TransferResponse> call({
    required String toAccountId,
    required double amount,
    String? description,
  }) {
    return _repository.transfer(
      toAccountId: toAccountId,
      amount: amount,
      description: description,
    );
  }
}
