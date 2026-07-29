import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/dashboard/data/dto/bank_card_dto.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';

class ApiCardRepository implements CardRepository {
  ApiCardRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  @override
  Future<BankCard> getMyCard() async {
    final json = await _apiService.get(ApiRoutes.card);
    return BankCardDto.fromJson(json).toDomain();
  }
}
