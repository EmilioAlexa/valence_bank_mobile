import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/use_cases/get_my_card.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({
    required GetMyAccount getMyAccount,
    required GetMyCard getMyCard,
  })  : _getMyAccount = getMyAccount,
        _getMyCard = getMyCard;

  final GetMyAccount _getMyAccount;
  final GetMyCard _getMyCard;

  Account? _account;
  BankCard? _card;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isDisposed = false;
  Future<void>? _loadInProgress;

  Account? get account => _account;
  BankCard? get card => _card;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  Future<void> load({bool force = false}) {
    if (!force && _account != null && _card != null) {
      return Future<void>.value();
    }
    final active = _loadInProgress;
    if (active != null) return active;
    final request = _load();
    _loadInProgress = request;
    return request.whenComplete(() {
      if (identical(_loadInProgress, request)) _loadInProgress = null;
    });
  }

  Future<void> _load() async {
    _isLoading = true;
    _errorMessage = null;
    _notify();
    try {
      final results = await Future.wait<Object>([
        _getMyAccount(),
        _getMyCard(),
      ]);
      _account = results[0] as Account;
      _card = results[1] as BankCard;
    } on ApiException catch (error) {
      _errorMessage = error.statusCode == 401
          ? 'Tu sesión expiró. Inicia sesión nuevamente.'
          : error.message;
    } catch (_) {
      _errorMessage = 'No fue posible cargar la cuenta.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
