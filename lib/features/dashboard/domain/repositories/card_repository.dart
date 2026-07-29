import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';

abstract interface class CardRepository implements Repository {
  Future<BankCard> getMyCard();
}
