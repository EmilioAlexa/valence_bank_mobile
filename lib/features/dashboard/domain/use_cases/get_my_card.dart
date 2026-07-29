import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';

class GetMyCard {
  const GetMyCard(this._repository);

  final CardRepository _repository;

  Future<BankCard> call() => _repository.getMyCard();
}
