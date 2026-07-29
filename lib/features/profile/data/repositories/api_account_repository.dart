import 'package:valence_mobile/core/constants/api_routes.dart';
import 'package:valence_mobile/core/services/api_service.dart';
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
    return Account.fromJson(json);
  }

  @override
  Future<RecipientAccount> findByClabe(String clabe) async {
    final json = await _apiService.get(
      ApiRoutes.account,
      queryParameters: {'clabe': clabe},
    );
    return RecipientAccount.fromJson(json);
  }

  @override
  Future<RecipientAccount> findByCardNumber(String cardNumber) async {
    final json = await _apiService.get(
      ApiRoutes.account,
      queryParameters: {'cardNumber': cardNumber},
    );
    return RecipientAccount.fromJson(json);
  }

  @override
  Future<Account> updateName(String name) async {
    final json = await _apiService.patch(
      ApiRoutes.myAccount,
      body: {'name': name},
    );
    return Account.fromJson(json);
  }
}
