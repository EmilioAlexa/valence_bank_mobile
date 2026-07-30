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
  String? _accountErrorMessage;
  String? _cardErrorMessage;
  bool _isAccountLoading = false;
  bool _isCardLoading = false;
  bool _hasNoCard = false;
  bool _isDisposed = false;
  Future<void>? _accountRequest;
  Future<void>? _cardRequest;

  Account? get account => _account;
  BankCard? get card => _card;
  String? get accountErrorMessage => _accountErrorMessage;
  String? get cardErrorMessage => _cardErrorMessage;
  bool get isAccountLoading => _isAccountLoading;
  bool get isCardLoading => _isCardLoading;
  bool get hasNoCard => _hasNoCard;

  void replaceAccount(Account account) {
    if (_isDisposed) return;
    _account = account;
    _accountErrorMessage = null;
    _notify();
  }

  Future<void> load({bool force = false}) async {
    await Future.wait([
      loadAccount(force: force),
      loadCard(force: force),
    ]);
  }

  Future<void> loadAccount({bool force = false}) {
    if (!force && _account != null) return Future<void>.value();
    final active = _accountRequest;
    if (active != null) return active;
    final request = _loadAccount();
    _accountRequest = request;
    return request.whenComplete(() {
      if (identical(_accountRequest, request)) {
        _accountRequest = null;
      }
    });
  }

  Future<void> loadCard({bool force = false}) {
    if (!force && (_card != null || _hasNoCard)) {
      return Future<void>.value();
    }
    final active = _cardRequest;
    if (active != null) return active;
    final request = _loadCard();
    _cardRequest = request;
    return request.whenComplete(() {
      if (identical(_cardRequest, request)) {
        _cardRequest = null;
      }
    });
  }

  Future<void> _loadAccount() async {
    _isAccountLoading = true;
    _accountErrorMessage = null;
    _notify();
    try {
      _account = await _getMyAccount();
    } on ApiException catch (error) {
      _accountErrorMessage = _messageFor(error, resource: 'account');
    } catch (_) {
      _accountErrorMessage = 'No fue posible cargar la cuenta.';
    } finally {
      _isAccountLoading = false;
      _notify();
    }
  }

  Future<void> _loadCard() async {
    _isCardLoading = true;
    _cardErrorMessage = null;
    _hasNoCard = false;
    _notify();
    try {
      _card = await _getMyCard();
    } on ApiException catch (error) {
      if (error.statusCode == 404) {
        _card = null;
        _hasNoCard = true;
      } else {
        _cardErrorMessage = _messageFor(error, resource: 'card');
      }
    } catch (_) {
      _cardErrorMessage = 'No fue posible cargar la tarjeta.';
    } finally {
      _isCardLoading = false;
      _notify();
    }
  }

  String _messageFor(ApiException error, {required String resource}) {
    if (error.statusCode == 401) {
      return 'Tu sesión expiró. Inicia sesión nuevamente.';
    }
    return error.message.isEmpty
        ? 'No fue posible cargar la $resource.'
        : error.message;
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
