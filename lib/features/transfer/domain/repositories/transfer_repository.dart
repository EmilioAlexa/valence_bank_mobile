import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/transfer/domain/models/transfer_response.dart';

abstract interface class TransferRepository implements Repository {
  Future<TransferResponse> transfer({
    required String toAccountId,
    required double amount,
    String? description,
  });
}
