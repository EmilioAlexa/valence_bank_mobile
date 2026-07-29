import 'package:flutter/foundation.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';

class TransactionsController extends ChangeNotifier {
  TransactionsController({
    required GetMovements getMovements,
    this.pageSize = 10,
  }) : _getMovements = getMovements;

  final GetMovements _getMovements;
  final int pageSize;

  final List<Transaction> _transactions = [];
  String? _errorMessage;
  bool _isInitialLoading = false;
  bool _isLoadingNextPage = false;
  bool _hasMore = true;
  bool _isDisposed = false;
  int _nextPage = 1;
  Future<void>? _requestInProgress;

  List<Transaction> get transactions =>
      List<Transaction>.unmodifiable(_transactions);
  String? get errorMessage => _errorMessage;
  bool get isInitialLoading => _isInitialLoading;
  bool get isLoadingNextPage => _isLoadingNextPage;
  bool get hasMore => _hasMore;

  Future<void> loadInitial({bool force = false}) {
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
      _transactions.addAll(page);
      _hasMore = page.length == pageSize;
      if (page.isNotEmpty) _nextPage++;
    } on ApiException catch (error) {
      _errorMessage = error.statusCode == 401
          ? 'Tu sesión expiró. Inicia sesión nuevamente.'
          : error.message;
    } catch (_) {
      _errorMessage = 'No fue posible cargar los movimientos.';
    } finally {
      _isInitialLoading = false;
      _isLoadingNextPage = false;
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
