import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/exceptions/document_exception.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/models/pdf_receipt_data.dart';
import 'package:valence_mobile/core/services/local_authentication_service.dart';
import 'package:valence_mobile/core/services/pdf_document_service.dart';
import 'package:valence_mobile/core/services/pdf_share_service.dart';
import 'package:valence_mobile/core/services/receipt_timestamp_resolver.dart';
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
    required LocalAuthenticationService localAuthenticationService,
    required PdfDocumentService pdfDocumentService,
    required PdfShareService pdfShareService,
  })  : _createDeposit = createDeposit,
        _getMyAccount = getMyAccount,
        _getMovements = getMovements,
        _localAuthenticationService = localAuthenticationService,
        _pdfDocumentService = pdfDocumentService,
        _pdfShareService = pdfShareService;

  final CreateDeposit _createDeposit;
  final GetMyAccount _getMyAccount;
  final GetMovements _getMovements;
  final LocalAuthenticationService _localAuthenticationService;
  final PdfDocumentService _pdfDocumentService;
  final PdfShareService _pdfShareService;

  DepositResponse? _response;
  Account? _refreshedAccount;
  List<Transaction> _refreshedMovements = const [];
  String? _errorMessage;
  String? _refreshWarning;
  PdfReceiptData? _receipt;
  bool _isSubmitting = false;
  bool _isSharing = false;
  bool _isDisposed = false;

  DepositResponse? get response => _response;
  Account? get refreshedAccount => _refreshedAccount;
  List<Transaction> get refreshedMovements => _refreshedMovements;
  String? get errorMessage => _errorMessage;
  String? get refreshWarning => _refreshWarning;
  PdfReceiptData? get receipt => _receipt;
  bool get isSubmitting => _isSubmitting;
  bool get isSharing => _isSharing;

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
    _receipt = null;
    _errorMessage = null;
    _refreshWarning = null;
    _notify();
    try {
      final authorization =
          await _localAuthenticationService.authorizeSensitiveOperation();
      if (!authorization.isAuthenticated) {
        _errorMessage = authorization.message;
        return false;
      }
      _response = await _createDeposit(
        amount: amount,
        description:
            normalizedDescription.isEmpty ? null : normalizedDescription,
      );
      _receipt = PdfReceiptData(
        title: 'Deposit receipt',
        amount: amount,
        reference: _response!.data.transactionId,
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
        _receipt = _receipt?.copyWith(
          operationDateTime: ReceiptTimestampResolver.fromMovements(
            operationReference: _response!.data.transactionId,
            movements: _refreshedMovements,
          ),
        );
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

  Future<bool> shareReceipt() async {
    final receipt = _receipt;
    if (receipt == null || _isSharing) return false;
    _isSharing = true;
    _errorMessage = null;
    _notify();
    try {
      final bytes = await _pdfDocumentService.createReceipt(receipt);
      await _pdfShareService.share(
        bytes: bytes,
        fileName: 'valence-deposit-receipt.pdf',
        title: 'Valence deposit receipt',
      );
      return true;
    } on DocumentException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'The deposit receipt could not be shared.';
      return false;
    } finally {
      _isSharing = false;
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
