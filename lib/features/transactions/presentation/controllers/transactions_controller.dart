import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/exceptions/document_exception.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/models/pdf_movement_row.dart';
import 'package:valence_mobile/core/services/pdf_document_service.dart';
import 'package:valence_mobile/core/services/pdf_share_service.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/transactions/data/mappers/movement_report_mapper.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';

class TransactionsController extends ChangeNotifier {
  TransactionsController({
    required GetMovements getMovements,
    required PdfDocumentService pdfDocumentService,
    required PdfShareService pdfShareService,
    GetMyAccount? getMyAccount,
    String? Function()? currentSessionId,
    this.pageSize = 10,
  })  : _getMovements = getMovements,
        _pdfDocumentService = pdfDocumentService,
        _pdfShareService = pdfShareService,
        _getMyAccount = getMyAccount,
        _currentSessionId = currentSessionId ?? _defaultSessionId;

  final GetMovements _getMovements;
  final PdfDocumentService _pdfDocumentService;
  final PdfShareService _pdfShareService;
  final GetMyAccount? _getMyAccount;
  final String? Function() _currentSessionId;
  final int pageSize;

  final List<Transaction> _transactions = [];
  String? _errorMessage;
  bool _isInitialLoading = false;
  bool _isLoadingNextPage = false;
  bool _hasMore = true;
  bool _isDisposed = false;
  bool _isSharingReport = false;
  int _nextPage = 1;
  Future<void>? _requestInProgress;
  String? _sessionId;
  int _generation = 0;

  List<Transaction> get transactions =>
      List<Transaction>.unmodifiable(_transactions);
  String? get errorMessage => _errorMessage;
  bool get isInitialLoading => _isInitialLoading;
  bool get isLoadingNextPage => _isLoadingNextPage;
  bool get hasMore => _hasMore;
  bool get isSharingReport => _isSharingReport;

  Future<void> loadInitial({bool force = false}) {
    _synchronizeSession();
    if (!force && (_transactions.isNotEmpty || _isInitialLoading)) {
      return Future<void>.value();
    }
    if (_requestInProgress != null) return _requestInProgress!;
    _transactions.clear();
    _nextPage = 1;
    _hasMore = true;
    return _loadPage(initial: true);
  }

  Future<void> loadNextPage() {
    _synchronizeSession();
    if (!_hasMore || _isInitialLoading || _isLoadingNextPage) {
      return Future<void>.value();
    }
    final active = _requestInProgress;
    if (active != null) return active;
    return _loadPage(initial: false);
  }

  Future<void> _loadPage({required bool initial}) {
    final request = _performLoad(initial: initial);
    _requestInProgress = request;
    return request.whenComplete(() {
      if (identical(_requestInProgress, request)) _requestInProgress = null;
    });
  }

  Future<void> _performLoad({required bool initial}) async {
    final requestGeneration = _generation;
    final requestSessionId = _sessionId;
    if (initial) {
      _isInitialLoading = true;
    } else {
      _isLoadingNextPage = true;
    }
    _errorMessage = null;
    _notify();
    try {
      final page = await _getMovements(
        PageRequest(page: _nextPage, pageSize: pageSize),
      );
      if (!_isCurrentRequest(requestGeneration, requestSessionId)) return;
      _transactions.addAll(page);
      _hasMore = page.length == pageSize;
      if (page.isNotEmpty) _nextPage++;
    } on ApiException catch (error) {
      if (!_isCurrentRequest(requestGeneration, requestSessionId)) return;
      _errorMessage = error.statusCode == 401
          ? 'Tu sesión expiró. Inicia sesión nuevamente.'
          : error.message;
    } catch (_) {
      if (!_isCurrentRequest(requestGeneration, requestSessionId)) return;
      _errorMessage = 'No fue posible cargar los movimientos.';
    } finally {
      if (_isCurrentRequest(requestGeneration, requestSessionId)) {
        _isInitialLoading = false;
        _isLoadingNextPage = false;
        _notify();
      }
    }
  }

  Future<bool> shareLoadedReport() async {
    _synchronizeSession();
    if (_isSharingReport || _transactions.isEmpty) return false;
    final reportGeneration = _generation;
    final reportSessionId = _sessionId;
    _isSharingReport = true;
    _errorMessage = null;
    _notify();
    try {
      final rows =
          _transactions.map(MovementReportMapper.toRow).toList(growable: false);
      Account? account;
      final getMyAccount = _getMyAccount;
      if (getMyAccount != null) {
        try {
          account = await getMyAccount();
        } catch (_) {
          // Account metadata is optional and must not block the report.
        }
      }
      if (!_isCurrentRequest(reportGeneration, reportSessionId)) return false;
      final bytes = await _pdfDocumentService.createMovementReport(
        rows,
        metadata: PdfMovementReportMetadata(
          userName: account?.name,
          maskedClabe: _maskClabe(account?.clabe),
        ),
      );
      if (!_isCurrentRequest(reportGeneration, reportSessionId)) return false;
      await _pdfShareService.share(
        bytes: bytes,
        fileName: 'valence-loaded-movements.pdf',
        title: 'Valence loaded movements report',
      );
      return true;
    } on DocumentException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'The movement report could not be shared.';
      return false;
    } finally {
      _isSharingReport = false;
      _notify();
    }
  }

  static String? _maskClabe(String? clabe) {
    if (clabe == null || clabe.length < 4) return null;
    return '**** **** **** **${clabe.substring(clabe.length - 4)}';
  }

  void replaceFirstPage(List<Transaction> transactions) {
    _synchronizeSession();
    if (_isDisposed) return;
    _transactions
      ..clear()
      ..addAll(transactions);
    _nextPage = transactions.isEmpty ? 1 : 2;
    _hasMore = transactions.length == pageSize;
    _errorMessage = null;
    _notify();
  }

  void resetForSession(String? sessionId) {
    if (_isDisposed && sessionId != null) return;
    if (_sessionId == sessionId) return;
    _generation++;
    _sessionId = sessionId;
    _requestInProgress = null;
    _transactions.clear();
    _errorMessage = null;
    _isInitialLoading = false;
    _isLoadingNextPage = false;
    _hasMore = true;
    _isSharingReport = false;
    _nextPage = 1;
    _notify();
  }

  void _synchronizeSession() {
    final current = _currentSessionId();
    if (current != _sessionId) resetForSession(current);
  }

  bool _isCurrentRequest(int generation, String? sessionId) {
    return !_isDisposed &&
        generation == _generation &&
        sessionId == _currentSessionId();
  }

  static String _defaultSessionId() => 'default-session';

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
