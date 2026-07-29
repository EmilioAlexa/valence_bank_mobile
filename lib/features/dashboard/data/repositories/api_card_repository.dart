import 'package:valence_mobile/features/dashboard/data/services/card_data_service.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';

class ApiCardRepository implements CardRepository {
  ApiCardRepository({required CardDataService dataService})
      : _dataService = dataService;

  final CardDataService _dataService;

  @override
  Future<BankCard> getMyCard() async {
    final json = await _dataService.getMyCard();
    return BankCard.fromJson(json);
  }
}
