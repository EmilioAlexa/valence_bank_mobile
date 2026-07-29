import 'package:valence_mobile/features/profile/data/services/account_data_service.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/models/recipient_account.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_file.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';

class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository({required AccountDataService dataService})
      : _dataService = dataService;

  final AccountDataService _dataService;

  @override
  Future<Account> getMyAccount() async {
    final json = await _dataService.getMyAccount();
    return Account.fromJson(json);
  }

  @override
  Future<RecipientAccount> findByClabe(String clabe) async {
    final json = await _dataService.findByClabe(clabe);
    return RecipientAccount.fromJson(json);
  }

  @override
  Future<RecipientAccount> findByCardNumber(String cardNumber) async {
    final json = await _dataService.findByCardNumber(cardNumber);
    return RecipientAccount.fromJson(json);
  }

  @override
  Future<Account> updateName(String name) async {
    final json = await _dataService.updateName(name);
    return Account.fromJson(json);
  }

  @override
  Future<Account> updateProfilePhoto(ProfilePhotoFile photo) async {
    final json = await _dataService.updateProfilePhoto(photo);
    return Account.fromJson(json);
  }
}
