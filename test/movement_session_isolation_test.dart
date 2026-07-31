import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/services/access_token_provider.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/core/services/pdf_document_service.dart';
import 'package:valence_mobile/core/services/pdf_share_service.dart';
import 'package:valence_mobile/features/transactions/data/mappers/movement_report_mapper.dart';
import 'package:valence_mobile/features/transactions/data/repositories/api_movement_repository.dart';
import 'package:valence_mobile/features/transactions/data/services/movement_data_service.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';
import 'package:valence_mobile/features/transactions/domain/services/movement_classifier.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/transactions/presentation/controllers/transactions_controller.dart';

void main() {
  test(
      'logout A then login C clears A immediately and ignores its late response',
      () async {
    var sessionId = 'A';
    final pendingA = Completer<List<Transaction>>();
    final repository = _SessionRepository(
      currentSession: () => sessionId,
      pages: {
        'C': {1: const []},
      },
      pending: {'A': pendingA},
    );
    final controller = _controller(repository, () => sessionId);

    final oldRequest = controller.loadInitial();
    expect(controller.isInitialLoading, isTrue);
    sessionId = 'C';
    controller.resetForSession(sessionId);

    expect(controller.transactions, isEmpty);
    expect(controller.isInitialLoading, isFalse);
    expect(controller.hasMore, isTrue);

    pendingA.complete([
      _movement(MovementType.deposit, amount: 100),
      _movement(MovementType.withdrawal, amount: 20),
    ]);
    await oldRequest;
    expect(controller.transactions, isEmpty);

    await controller.loadInitial();
    expect(controller.transactions, isEmpty);
    expect(controller.hasMore, isFalse);
    controller.dispose();
  });

  test('A, B and C receive only their session pages and pageSize is pagination',
      () async {
    var sessionId = 'A';
    final repository = _SessionRepository(
      currentSession: () => sessionId,
      pages: {
        'A': {
          1: [
            _movement(MovementType.deposit, amount: 100),
            _movement(MovementType.withdrawal, amount: 25),
          ],
          2: [
            _movement(
              MovementType.transfer,
              direction: TransferDirection.outgoing,
              amount: 10,
            ),
          ],
        },
        'B': {
          1: [
            _movement(
              MovementType.transfer,
              direction: TransferDirection.incoming,
              amount: 10,
            ),
          ],
        },
        'C': {1: const []},
      },
    );
    final controller = _controller(repository, () => sessionId, pageSize: 2);

    await controller.loadInitial();
    controller.resetForSession('A');
    expect(controller.transactions, hasLength(2));
    await controller.loadNextPage();
    expect(controller.transactions, hasLength(3));
    expect(
      controller.transactions.last.transferDirection,
      TransferDirection.outgoing,
    );

    sessionId = 'B';
    controller.resetForSession(sessionId);
    await controller.loadInitial();
    expect(controller.transactions, hasLength(1));
    expect(
      controller.transactions.single.transferDirection,
      TransferDirection.incoming,
    );

    sessionId = 'C';
    controller.resetForSession(sessionId);
    await controller.loadInitial();
    expect(controller.transactions, isEmpty);

    expect(repository.requests, [
      const _Request('A', 1, 2),
      const _Request('A', 2, 2),
      const _Request('B', 1, 2),
      const _Request('C', 1, 2),
    ]);
    controller.dispose();
  });

  test('classifier supplies PDF and UI labels without generic numbered titles',
      () {
    expect(
      MovementClassifier.label(_movement(MovementType.deposit)),
      'Deposit',
    );
    expect(
      MovementClassifier.label(_movement(MovementType.withdrawal)),
      'Withdrawal',
    );
    expect(
      MovementClassifier.label(
        _movement(
          MovementType.transfer,
          direction: TransferDirection.incoming,
        ),
      ),
      'Incoming transfer',
    );
    expect(
      MovementClassifier.label(
        _movement(
          MovementType.transfer,
          direction: TransferDirection.outgoing,
        ),
      ),
      'Outgoing transfer',
    );
  });

  test('GET movements uses JWT and only page pagination query parameters',
      () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode([
          {
            'id': 'transaction-id',
            'type': 'deposit',
            'amount': 50,
            'description': 'Test',
            'status': 'completed',
            'created_at': '2026-07-30T15:45:00Z',
          },
        ]),
        200,
      );
    });
    final api = ApiService(
      tokenProvider: _TokenProvider(),
      client: client,
      baseUrl: 'https://api.example.test',
    );
    final repository = ApiMovementRepository(
      dataService: MovementDataService(apiService: api),
    );

    final movements = await repository.getMovements(
      const PageRequest(page: 2, pageSize: 5),
    );

    expect(captured.headers['Authorization'], 'Bearer session-token');
    expect(captured.url.queryParameters, {'page': '2', 'pageSize': '5'});
    expect(captured.url.queryParameters.containsKey('accountId'), isFalse);
    expect(movements.single.type, MovementType.deposit);
    api.dispose();
  });

  test('movement report mapper preserves app order and classified titles', () {
    final movements = [
      _movement(MovementType.withdrawal),
      _movement(MovementType.deposit),
      _movement(
        MovementType.transfer,
        direction: TransferDirection.outgoing,
      ),
    ];
    final rows = movements.map(MovementReportMapper.toRow).toList();

    expect(
      rows.map((row) => row.title),
      ['Withdrawal', 'Deposit', 'Outgoing transfer'],
    );
    expect(rows.any((row) => row.title.startsWith('Movement ')), isFalse);
  });
}

TransactionsController _controller(
  MovementRepository repository,
  String? Function() currentSession, {
  int pageSize = 10,
}) {
  return TransactionsController(
    getMovements: GetMovements(repository),
    pdfDocumentService: const PdfDocumentService(),
    pdfShareService: PdfShareService(),
    currentSessionId: currentSession,
    pageSize: pageSize,
  );
}

Transaction _movement(
  MovementType type, {
  TransferDirection direction = TransferDirection.none,
  double? amount,
}) {
  return Transaction(
    type: type,
    transferDirection: direction,
    amount: amount,
  );
}

class _SessionRepository implements MovementRepository {
  _SessionRepository({
    required this.currentSession,
    required this.pages,
    this.pending = const {},
  });

  final String Function() currentSession;
  final Map<String, Map<int, List<Transaction>>> pages;
  final Map<String, Completer<List<Transaction>>> pending;
  final List<_Request> requests = [];

  @override
  Future<List<Transaction>> getMovements(PageRequest pageRequest) {
    final session = currentSession();
    requests.add(_Request(session, pageRequest.page, pageRequest.pageSize));
    final delayed = pending[session];
    if (delayed != null && !delayed.isCompleted) return delayed.future;
    return Future.value(pages[session]?[pageRequest.page] ?? const []);
  }
}

class _Request {
  const _Request(this.session, this.page, this.pageSize);

  final String session;
  final int page;
  final int pageSize;

  @override
  bool operator ==(Object other) {
    return other is _Request &&
        other.session == session &&
        other.page == page &&
        other.pageSize == pageSize;
  }

  @override
  int get hashCode => Object.hash(session, page, pageSize);

  @override
  String toString() => '$session page=$page pageSize=$pageSize';
}

class _TokenProvider implements AccessTokenProvider {
  @override
  Future<String> getAccessToken({bool forceRefresh = false}) async {
    return 'session-token';
  }
}
