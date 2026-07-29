import 'package:valence_mobile/features/deposit/domain/models/deposit_response.dart';
import 'package:valence_mobile/features/deposit/domain/repositories/deposit_repository.dart';

class CreateDeposit {
  const CreateDeposit(this._repository);

  final DepositRepository _repository;

  Future<DepositResponse> call({
    required double amount,
    String? description,
  }) {
    return _repository.deposit(
      amount: amount,
      description: description,
    );
  }
}
