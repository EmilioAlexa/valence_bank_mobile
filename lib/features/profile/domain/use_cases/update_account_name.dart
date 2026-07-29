import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';

class UpdateAccountName {
  const UpdateAccountName(this._repository);

  final AccountRepository _repository;

  Future<Account> call(String name) => _repository.updateName(name);
}
