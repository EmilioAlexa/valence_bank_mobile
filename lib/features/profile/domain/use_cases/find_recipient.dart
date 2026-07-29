import 'package:valence_mobile/features/profile/domain/models/recipient_account.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';

enum RecipientIdentifierType { clabe, cardNumber }

class FindRecipient {
  const FindRecipient(this._repository);

  final AccountRepository _repository;

  Future<RecipientAccount> call({
    required RecipientIdentifierType type,
    required String value,
  }) {
    return switch (type) {
      RecipientIdentifierType.clabe => _repository.findByClabe(value),
      RecipientIdentifierType.cardNumber => _repository.findByCardNumber(value),
    };
  }
}
