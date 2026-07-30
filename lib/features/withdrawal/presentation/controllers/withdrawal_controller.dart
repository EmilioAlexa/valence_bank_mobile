import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/exceptions/document_exception.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/models/pdf_receipt_data.dart';
import 'package:valence_mobile/core/services/local_authentication_service.dart';
import 'package:valence_mobile/core/services/pdf_document_service.dart';
import 'package:valence_mobile/core/services/pdf_share_service.dart';
import 'package:valence_mobile/core/services/receipt_timestamp_resolver.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/withdrawal/domain/models/withdrawal_response.dart';
import 'package:valence_mobile/features/withdrawal/domain/use_cases/create_withdrawal.dart';

class WithdrawalController extends ChangeNotifier {
  WithdrawalController({
    required CreateWithdrawal createWithdrawal,
    required GetMyAccount getMyAccount,
    required GetMovements getMovements,
    required LocalAuthenticationService localAuthenticationService,
    required PdfDocumentService pdfDocumentService,
    required PdfShareService pdfShareService,
  })  : _createWithdrawal = createWithdrawal,
        _getMyAccount = getMyAccount,
        _getMovements = getMovements,
        _localAuthenticationService = localAuthenticationService,
        _pdfDocumentService = pdfDocumentService,
        _pdfShareService = pdfShareService;

  final CreateWithdrawal _createWithdrawal;
  final GetMyAccount _getMyAccount;
  final GetMovements _getMovements;
  final LocalAuthenticationService _localAuthenticationService;
  final PdfDocumentService _pdfDocumentService;
  final PdfShareService _pdfShareService;

  WithdrawalResponse? _response;
  PdfReceiptData? _receipt;
  Account? _refreshedAccount;
  List<Transaction> _refreshedMovements = const [];
  String? _errorMessage;
  String? _refreshWarning;
  bool _isSubmitting = false;
  bool _isSharing = false;
  bool _isDisposed = false;

  WithdrawalResponse? get response => _response;
  Account? get refreshedAccount => _refreshedAccount;
  List<Transaction> get refreshedMovements => _refreshedMovements;
  String? get errorMessage => _errorMessage;
  String? get refreshWarning => _refreshWarning;
  bool get isSubmitting => _isSubmitting;
  bool get isSharing => _isSharing;

  Future<bool> submit({
    required double? amount,
    required String description,
  }) async {
    if (_isSubmitting) return false;
    if (amount == null || amount <= 0 || amount > 1000000) {
      _setError('Enter an amount greater than 0 and up to 1,000,000.');
      return false;
    }
    if ((amount * 100).roundToDouble() != amount * 100) {
      _setError('The amount can have at most 2 decimal places.');
      return false;
    }
    final normalizedDescription = description.trim();
    if (normalizedDescription.length > 255) {
      _setError('The description cannot exceed 255 characters.');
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
      _response = await _createWithdrawal(
        amount: amount,
        description:
            normalizedDescription.isEmpty ? null : normalizedDescription,
      );
      _receipt = PdfReceiptData(
        title: 'Withdrawal receipt',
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
            'The withdrawal completed, but the balance and movements '
            'could not be refreshed.';
      }
      return true;
    } on ApiException catch (error) {
      _setError(
        error.statusCode == 401
            ? 'Your session expired. Sign in again.'
            : error.message,
      );
      return false;
    } catch (_) {
      _setError('The withdrawal could not be completed.');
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
        fileName: 'valence-withdrawal-receipt.pdf',
        title: 'Valence withdrawal receipt',
      );
      return true;
    } on DocumentException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'The withdrawal receipt could not be shared.';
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
