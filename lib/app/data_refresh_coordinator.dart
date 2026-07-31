import 'package:flutter/foundation.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';

class DataRefreshCoordinator extends ChangeNotifier {
  Account? _account;

  Account? get account => _account;

  void accountChanged(Account account) {
    _account = account;
    notifyListeners();
  }

  void clear() {
    _account = null;
    notifyListeners();
  }
}
