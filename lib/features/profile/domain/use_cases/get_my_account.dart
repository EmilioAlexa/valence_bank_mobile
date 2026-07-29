import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';

class GetMyAccount {
  const GetMyAccount(this._repository);

  final AccountRepository _repository;

  Future<Account> call() => _repository.getMyAccount();
}
