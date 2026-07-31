import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:valence_mobile/core/extensions/date_time_formatting.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/models/pdf_receipt_data.dart';
import 'package:valence_mobile/core/services/access_token_provider.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/core/services/pdf_document_service.dart';
import 'package:valence_mobile/core/services/pdf_share_service.dart';
import 'package:valence_mobile/core/theme/app_theme.dart';
import 'package:valence_mobile/features/dashboard/data/dto/card_dto.dart';
import 'package:valence_mobile/features/dashboard/data/repositories/api_card_repository.dart';
import 'package:valence_mobile/features/dashboard/data/services/card_data_service.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';
import 'package:valence_mobile/features/dashboard/domain/use_cases/get_my_card.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_video_controller.dart';
import 'package:valence_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:valence_mobile/features/profile/data/services/profile_photo_picker_service.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/models/profile_photo_file.dart';
import 'package:valence_mobile/features/profile/domain/models/recipient_account.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/update_account_name.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/update_profile_photo.dart';
import 'package:valence_mobile/features/profile/presentation/controllers/profile_controller.dart';
import 'package:valence_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:valence_mobile/features/transactions/data/dto/transaction_dto.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/transactions/presentation/controllers/transactions_controller.dart';
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';

void main() {
  group('CardDto', () {
    test('parses the backend object contract', () {
      final dto = CardDto.fromResponse({
        'cvv': '123',
        'card_number': '4111111111111234',
        'expiry_date': '08/29',
      });
      expect(dto?.cardNumber, '4111111111111234');
      expect(dto?.expiryDate, '08/29');
      expect(dto?.toJson().containsKey('cvv'), isFalse);
    });

    test('accepts a defensive one-card array', () {
      final dto = CardDto.fromResponse([
        {'card_number': '4111111111111234', 'expiry_date': '08/29'},
      ]);
      expect(dto?.cardNumber, endsWith('1234'));
    });

    test('maps an empty array to no card', () {
      expect(CardDto.fromResponse(const []), isNull);
    });

    test('allows the proven response fields to be absent when optional', () {
      final dto = CardDto.fromResponse({'card_number': '4111111111111234'});
      expect(dto?.expiryDate, isNull);
    });
  });

  test('card repository maps the direct GET /card response', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/card');
      return http.Response(
        jsonEncode({
          'cvv': '999',
          'card_number': '4111111111111234',
          'expiry_date': '08/29',
        }),
        200,
      );
    });
    final api = ApiService(
      tokenProvider: _TokenProvider(),
      client: client,
      baseUrl: 'https://api.example.test',
    );
    final repository = ApiCardRepository(
      dataService: CardDataService(apiService: api),
    );

    final card = await repository.getMyCard();
    expect(card.cardNumber, endsWith('1234'));
    expect(card.expiryDate, '08/29');
    api.dispose();
  });

  testWidgets('Valence card remains masked on a small dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dashboardController = DashboardController(
      getMyAccount: GetMyAccount(_AccountRepository()),
      getMyCard: GetMyCard(_CardRepository()),
    );
    await dashboardController.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: DashboardPage(
          controller: dashboardController,
          videoController: _DashboardVideoController(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dashboard-bank-card')), findsOneWidget);
    expect(find.text('•••• •••• •••• 1234'), findsOneWidget);
    expect(find.textContaining('411111111111'), findsNothing);
    expect(find.textContaining('999'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    dashboardController.dispose();
  });

  testWidgets('recent transactions are limited and View all uses existing page',
      (tester) async {
    final movements = List.generate(
      6,
      (index) => Transaction(
        type: MovementType.deposit,
        transferDirection: TransferDirection.none,
        amount: index + 1,
        description: 'Movement $index',
      ),
    );
    final transactionsController = _transactionsController(movements);
    await transactionsController.loadInitial();
    final profileController = _profileController();
    await profileController.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        routes: {
          TransactionsPage.routeName: (_) => TransactionsPage(
                controller: transactionsController,
              ),
        },
        home: ProfilePage(
          controller: profileController,
          transactionsController: transactionsController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Movement 0'), findsOneWidget);
    expect(find.text('Movement 3'), findsOneWidget);
    expect(find.text('Movement 4'), findsNothing);
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionsPage), findsOneWidget);
    expect(find.text('Movement 5'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    profileController.dispose();
    transactionsController.dispose();
  });

  test('formats a real ISO timestamp after conversion to local time', () {
    final parsed = DateTime.parse('2026-07-30T15:45:00Z');
    expect(parsed.toLocalDateLabel(), isNotEmpty);
    expect(parsed.toLocalTimeLabel(), isNotEmpty);
    expect(parsed.toLocalDateTimeLabel(), contains('2026'));
  });

  test('classifies only explicit movement types', () {
    expect(
      TransactionDto.fromJson({'type': 'deposit'}).toDomain().type,
      MovementType.deposit,
    );
    expect(
      TransactionDto.fromJson({'type': 'transfer'}).toDomain().type,
      MovementType.transfer,
    );
    expect(
      TransactionDto.fromJson({'type': 'withdrawal'}).toDomain().type,
      MovementType.withdrawal,
    );
    expect(
      TransactionDto.fromJson({
        'description': 'deposit-like text',
      }).toDomain().type,
      MovementType.unknown,
    );
  });

  test('creates all receipt variants with and without official timestamp',
      () async {
    const service = PdfDocumentService();
    final operationTime = DateTime.parse('2026-07-30T15:45:00Z');
    final receipts = [
      PdfReceiptData(
        title: 'Transfer receipt',
        amount: 10,
        reference: 'reference',
        operationDateTime: operationTime,
      ),
      PdfReceiptData(
        title: 'Deposit receipt',
        amount: 20,
        reference: 'reference',
        operationDateTime: operationTime,
      ),
      PdfReceiptData(
        title: 'Withdrawal receipt',
        amount: 5,
        reference: 'reference',
        operationDateTime: operationTime,
      ),
      const PdfReceiptData(
        title: 'Deposit receipt',
        amount: 20,
        reference: 'reference',
      ),
    ];

    for (final receipt in receipts) {
      final bytes = await service.createReceipt(receipt);
      expect(bytes, isNotEmpty);
    }
  });
}

TransactionsController _transactionsController(List<Transaction> movements) {
  return TransactionsController(
    getMovements: GetMovements(_MovementRepository(movements)),
    pdfDocumentService: const PdfDocumentService(),
    pdfShareService: PdfShareService(),
  );
}

ProfileController _profileController() {
  final repository = _AccountRepository();
  return ProfileController(
    getMyAccount: GetMyAccount(repository),
    updateAccountName: UpdateAccountName(repository),
    updateProfilePhoto: UpdateProfilePhoto(repository),
    profilePhotoPickerService: ProfilePhotoPickerService(),
  );
}

class _TokenProvider implements AccessTokenProvider {
  @override
  Future<String> getAccessToken({bool forceRefresh = false}) async => 'token';
}

class _AccountRepository implements AccountRepository {
  Account account = const Account(
    id: 'account-id',
    userId: 'user-id',
    profilePhoto: '',
    name: 'Test User',
    clabe: '012345678901234567',
    balance: 1200,
  );

  @override
  Future<Account> getMyAccount() async => account;

  @override
  Future<Account> updateName(String name) async {
    account = account.copyWith(name: name);
    return account;
  }

  @override
  Future<RecipientAccount> findByCardNumber(String cardNumber) {
    throw UnimplementedError();
  }

  @override
  Future<RecipientAccount> findByClabe(String clabe) {
    throw UnimplementedError();
  }

  @override
  Future<Account> updateProfilePhoto(ProfilePhotoFile photo) {
    throw UnimplementedError();
  }
}

class _CardRepository implements CardRepository {
  @override
  Future<BankCard> getMyCard() async {
    return const BankCard(
      cardNumber: '4111111111111234',
      expiryDate: '08/29',
    );
  }
}

class _MovementRepository implements MovementRepository {
  const _MovementRepository(this.movements);

  final List<Transaction> movements;

  @override
  Future<List<Transaction>> getMovements(PageRequest pageRequest) async {
    return movements;
  }
}

class _DashboardVideoController extends DashboardVideoController {
  bool _initialized = false;

  @override
  double get aspectRatio => 16 / 9;

  @override
  bool get isCompleted => false;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get isPlaying => false;

  @override
  Widget buildVideo() => const ColoredBox(color: Colors.black);

  @override
  Future<void> initialize() async {
    _initialized = true;
    notifyListeners();
  }

  @override
  Future<void> pause() async {}

  @override
  Future<void> play() async {}

  @override
  Future<void> replay() async {}
}
