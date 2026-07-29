import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/deposit/domain/models/deposit_response.dart';

abstract interface class DepositRepository implements Repository {
  Future<DepositResponse> deposit({
    required double amount,
    String? description,
  });
}
