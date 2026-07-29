import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/features/deposit/domain/models/deposit_response.dart';
import 'package:valence_mobile/features/deposit/domain/use_cases/create_deposit.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';

class DepositController extends ChangeNotifier {
  DepositController({
    required CreateDeposit createDeposit,
    required GetMyAccount getMyAccount,
    required GetMovements getMovements,
  })  : _createDeposit = createDeposit,
        _getMyAccount = getMyAccount,
        _getMovements = getMovements;

  final CreateDeposit _createDeposit;
  final GetMyAccount _getMyAccount;
  final GetMovements _getMovements;

  DepositResponse? _response;
  Account? _refreshedAccount;
  List<Transaction> _refreshedMovements = const [];
  String? _errorMessage;
  String? _refreshWarning;
  bool _isSubmitting = false;
  bool _isDisposed = false;

  DepositResponse? get response => _response;
  Account? get refreshedAccount => _refreshedAccount;
  List<Transaction> get refreshedMovements => _refreshedMovements;
  String? get errorMessage => _errorMessage;
  String? get refreshWarning => _refreshWarning;
  bool get isSubmitting => _isSubmitting;

  Future<bool> submit({
    required double? amount,
    required String description,
  }) async {
    if (_isSubmitting) return false;
    if (amount == null || amount <= 0 || amount > 1000000) {
      _setError('Ingresa un monto mayor a 0 y menor o igual a 1,000,000.');
      return false;
    }
    if ((amount * 100).roundToDouble() != amount * 100) {
      _setError('El monto solo puede tener hasta 2 decimales.');
      return false;
    }
    final normalizedDescription = description.trim();
    if (normalizedDescription.length > 255) {
      _setError('La descripción no puede exceder 255 caracteres.');
      return false;
    }

    _isSubmitting = true;
    _response = null;
    _errorMessage = null;
    _refreshWarning = null;
    _notify();
    try {
      _response = await _createDeposit(
        amount: amount,
        description:
            normalizedDescription.isEmpty ? null : normalizedDescription,
      );
      try {
        final results = await Future.wait<Object>([
          _getMyAccount(),
          _getMovements(const PageRequest()),
        ]);
        _refreshedAccount = results[0] as Account;
        _refreshedMovements = results[1] as List<Transaction>;
      } catch (_) {
        _refreshWarning =
            'El depósito se completó, pero no se pudieron actualizar '
            'el saldo y los movimientos.';
      }
      return true;
    } on ApiException catch (error) {
      _setError(
        error.statusCode == 401
            ? 'Tu sesión expiró. Inicia sesión nuevamente.'
            : error.message,
      );
      return false;
    } catch (_) {
      _setError('No fue posible completar el depósito.');
      return false;
    } finally {
      _isSubmitting = false;
      _notify();
    }
  }

  void _setError(String message) {
    _errorMessage = message;
    _notify();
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
