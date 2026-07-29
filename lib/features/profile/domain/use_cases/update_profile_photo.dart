import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_file.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';

class UpdateProfilePhoto {
  const UpdateProfilePhoto(this._repository);

  final AccountRepository _repository;

  Future<Account> call(ProfilePhotoFile photo) {
    return _repository.updateProfilePhoto(photo);
  }
}
