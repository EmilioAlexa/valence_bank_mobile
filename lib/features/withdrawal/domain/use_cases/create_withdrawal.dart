import 'package:valence_mobile/features/withdrawal/domain/models/withdrawal_response.dart';
import 'package:valence_mobile/features/withdrawal/domain/repositories/withdrawal_repository.dart';

class CreateWithdrawal {
  const CreateWithdrawal(this._repository);

  final WithdrawalRepository _repository;

  Future<WithdrawalResponse> call({
    required double amount,
    String? description,
  }) {
    return _repository.withdraw(
      amount: amount,
      description: description,
    );
  }
}
