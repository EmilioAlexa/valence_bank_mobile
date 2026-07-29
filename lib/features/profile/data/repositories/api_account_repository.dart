import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/profile/data/dto/account_dto.dart';
import 'package:valence_mobile/features/profile/data/dto/recipient_account_dto.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/models/recipient_account.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';

class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  @override
  Future<Account> getMyAccount() async {
    final json = await _apiService.get(ApiRoutes.myAccount);
    return AccountDto.fromJson(json).toDomain();
  }

  @override
  Future<RecipientAccount> findByClabe(String clabe) async {
    final json = await _apiService.get(
      ApiRoutes.account,
      queryParameters: {'clabe': clabe},
    );
    return RecipientAccountDto.fromJson(json).toDomain();
  }

  @override
  Future<RecipientAccount> findByCardNumber(String cardNumber) async {
    final json = await _apiService.get(
      ApiRoutes.account,
      queryParameters: {'cardNumber': cardNumber},
    );
    return RecipientAccountDto.fromJson(json).toDomain();
  }

  @override
  Future<Account> updateName(String name) async {
    final json = await _apiService.patch(
      ApiRoutes.myAccount,
      body: {'name': name},
    );
    return AccountDto.fromJson(json).toDomain();
  }
}
