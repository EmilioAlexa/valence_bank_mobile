import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/features/dashboard/data/dto/card_dto.dart';
import 'package:valence_mobile/features/dashboard/data/services/card_data_service.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';

class ApiCardRepository implements CardRepository {
  ApiCardRepository({required CardDataService dataService})
      : _dataService = dataService;

  final CardDataService _dataService;

  @override
  Future<BankCard> getMyCard() async {
    final dto = CardDto.fromResponse(await _dataService.getMyCard());
    if (dto == null) {
      throw const ApiException(
        message: 'No card is associated with this account.',
        statusCode: 404,
      );
    }
    return dto.toDomain();
  }
}
