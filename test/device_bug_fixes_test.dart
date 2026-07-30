import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/core/models/page_request.dart';
import 'package:valence_mobile/core/services/access_token_provider.dart';
import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/core/services/pdf_document_service.dart';
import 'package:valence_mobile/core/services/pdf_share_service.dart';
import 'package:valence_mobile/core/theme/app_theme.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';
import 'package:valence_mobile/features/dashboard/domain/use_cases/get_my_card.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:valence_mobile/features/profile/data/repositories/api_account_repository.dart';
import 'package:valence_mobile/features/profile/data/services/account_data_service.dart';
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
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/transactions/presentation/controllers/transactions_controller.dart';
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';

void main() {
  test('recipient repository sends the shared Bearer token for both searches',
      () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(
        jsonEncode({
          'id': 'recipient-id',
          'profile_photo': '',
          'name': 'Recipient',
          'profile_photo_url': null,
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final apiService = ApiService(
      tokenProvider: _TokenProvider(),
      client: client,
      baseUrl: 'https://api.example.test',
    );
    final repository = ApiAccountRepository(
      dataService: AccountDataService(apiService: apiService),
    );

    await repository.findByClabe('012345678901234567');
    await repository.findByCardNumber('4111111111111111');

    expect(requests, hasLength(2));
    for (final request in requests) {
      expect(request.headers['Authorization'], 'Bearer test-access-token');
    }
    expect(requests.first.url.queryParameters['clabe'], isNotNull);
    expect(requests.last.url.queryParameters['cardNumber'], isNotNull);
    apiService.dispose();
  });

  group('profile fixes', () {
    testWidgets('profile details card keeps symmetric margins at small width',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = _profileController();
      await controller.load();

      final transactionsController = _transactionsController();
      await tester.pumpWidget(
        _app(
          ProfilePage(
            controller: controller,
            transactionsController: transactionsController,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rect = tester.getRect(
        find.byKey(const Key('profile-details-card')),
      );
      expect(rect.left, closeTo(16, 0.1));
      expect(320 - rect.right, closeTo(rect.left, 0.1));
      expect(tester.takeException(), isNull);
      controller.dispose();
      transactionsController.dispose();
    });

    testWidgets('successful name update closes once and refreshes profile',
        (tester) async {
      final controller = _profileController();
      await controller.load();
      final transactionsController = _transactionsController();
      await tester.pumpWidget(
        _app(
          ProfilePage(
            controller: controller,
            transactionsController: transactionsController,
          ),
        ),
      );

      await tester.tap(find.text('Edit profile'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Updated Name');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Updated Name'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
      controller.dispose();
      transactionsController.dispose();
    });
  });

  test('dashboard keeps account and card failures independent', () async {
    final accountRepository = _FakeAccountRepository();
    final cardFailure = DashboardController(
      getMyAccount: GetMyAccount(accountRepository),
      getMyCard: GetMyCard(
        _FakeCardRepository(
          error:
              const ApiException(message: 'Card unavailable', statusCode: 500),
        ),
      ),
    );
    await cardFailure.load();
    expect(cardFailure.account, isNotNull);
    expect(cardFailure.accountErrorMessage, isNull);
    expect(cardFailure.card, isNull);
    expect(cardFailure.cardErrorMessage, 'Card unavailable');

    final accountFailure = DashboardController(
      getMyAccount: GetMyAccount(
        _FakeAccountRepository(
          error: const ApiException(
            message: 'Account unavailable',
            statusCode: 500,
          ),
        ),
      ),
      getMyCard: GetMyCard(_FakeCardRepository()),
    );
    await accountFailure.load();
    expect(accountFailure.account, isNull);
    expect(accountFailure.accountErrorMessage, 'Account unavailable');
    expect(accountFailure.card, isNotNull);
    expect(accountFailure.cardErrorMessage, isNull);
    cardFailure.dispose();
    accountFailure.dispose();
  });

  testWidgets(
      'transactions uses the same light background standalone and embedded',
      (tester) async {
    final controller = _transactionsController();
    await controller.loadInitial();

    await tester.pumpWidget(_app(TransactionsPage(controller: controller)));
    await tester.pumpAndSettle();
    var scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppTheme.light.scaffoldBackgroundColor);

    await tester.pumpWidget(
      _app(
        Scaffold(
          bottomNavigationBar: NavigationBar(
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.receipt_long),
                label: 'Transactions',
              ),
              NavigationDestination(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
          body: TransactionsPage(embedded: true, controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final transactionScaffolds = tester
        .widgetList<Scaffold>(find.byType(Scaffold))
        .where((item) => item.backgroundColor != null);
    expect(
      transactionScaffolds.any(
        (item) =>
            item.backgroundColor == AppTheme.light.scaffoldBackgroundColor,
      ),
      isTrue,
    );
    expect(tester.takeException(), isNull);
    controller.dispose();
  });
}

Widget _app(Widget home) {
  return MaterialApp(theme: AppTheme.light, home: home);
}

ProfileController _profileController() {
  final repository = _FakeAccountRepository();
  return ProfileController(
    getMyAccount: GetMyAccount(repository),
    updateAccountName: UpdateAccountName(repository),
    updateProfilePhoto: UpdateProfilePhoto(repository),
    profilePhotoPickerService: ProfilePhotoPickerService(),
  );
}

TransactionsController _transactionsController() {
  return TransactionsController(
    getMovements: GetMovements(_FakeMovementRepository()),
    pdfDocumentService: const PdfDocumentService(),
    pdfShareService: PdfShareService(),
  );
}

class _TokenProvider implements AccessTokenProvider {
  @override
  Future<String> getAccessToken({bool forceRefresh = false}) async {
    return 'test-access-token';
  }
}

class _FakeAccountRepository implements AccountRepository {
  _FakeAccountRepository({this.error});

  final Object? error;
  Account account = const Account(
    id: 'account-id',
    userId: 'user-id',
    profilePhoto: '',
    name: 'Test User',
    clabe: '012345678901234567',
    balance: 1250,
  );

  @override
  Future<Account> getMyAccount() async {
    if (error != null) throw error!;
    return account;
  }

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

class _FakeCardRepository implements CardRepository {
  _FakeCardRepository({this.error});

  final Object? error;

  @override
  Future<BankCard> getMyCard() async {
    if (error != null) throw error!;
    return const BankCard(
      cardNumber: '4111111111111111',
      expiryDate: '12/30',
    );
  }
}

class _FakeMovementRepository implements MovementRepository {
  @override
  Future<List<Transaction>> getMovements(PageRequest pageRequest) async => [];
}
