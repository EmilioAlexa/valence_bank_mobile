import 'package:valence_mobile/core/repositories/repository.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/models/recipient_account.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_file.dart';

abstract interface class AccountRepository implements Repository {
  Future<Account> getMyAccount();

  Future<RecipientAccount> findByClabe(String clabe);

  Future<RecipientAccount> findByCardNumber(String cardNumber);

  Future<Account> updateName(String name);

  Future<Account> updateProfilePhoto(ProfilePhotoFile photo);
}
