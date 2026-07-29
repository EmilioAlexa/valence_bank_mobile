import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/withdrawal/domain/models/withdrawal_response.dart';

abstract interface class WithdrawalRepository implements Repository {
  Future<WithdrawalResponse> withdraw({
    required double amount,
    String? description,
  });
}
