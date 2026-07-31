import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/core/services/app_info_service.dart';
import 'package:valence_mobile/app/data_refresh_coordinator.dart';
import 'package:valence_mobile/core/services/local_authentication_service.dart';
import 'package:valence_mobile/core/services/pdf_document_service.dart';
import 'package:valence_mobile/core/services/pdf_share_service.dart';
import 'package:valence_mobile/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:valence_mobile/features/authentication/data/services/auth_service.dart';
import 'package:valence_mobile/features/authentication/data/services/supabase_session_manager.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:valence_mobile/features/dashboard/data/repositories/api_card_repository.dart';
import 'package:valence_mobile/features/dashboard/data/services/card_data_service.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';
import 'package:valence_mobile/features/deposit/data/repositories/api_deposit_repository.dart';
import 'package:valence_mobile/features/deposit/data/services/deposit_data_service.dart';
import 'package:valence_mobile/features/deposit/domain/repositories/deposit_repository.dart';
import 'package:valence_mobile/features/profile/data/repositories/api_account_repository.dart';
import 'package:valence_mobile/features/profile/data/services/account_data_service.dart';
import 'package:valence_mobile/features/profile/data/services/profile_photo_picker_service.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/splash/data/services/splash_delay_service.dart';
import 'package:valence_mobile/features/transactions/data/repositories/api_movement_repository.dart';
import 'package:valence_mobile/features/transactions/data/services/movement_data_service.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';
import 'package:valence_mobile/features/transactions/domain/use_cases/get_movements.dart';
import 'package:valence_mobile/features/transactions/presentation/controllers/transactions_controller.dart';
import 'package:valence_mobile/features/transfer/data/repositories/api_transfer_repository.dart';
import 'package:valence_mobile/features/transfer/data/services/transfer_data_service.dart';
import 'package:valence_mobile/features/transfer/domain/repositories/transfer_repository.dart';
import 'package:valence_mobile/features/withdrawal/data/repositories/api_withdrawal_repository.dart';
import 'package:valence_mobile/features/withdrawal/data/services/withdrawal_data_service.dart';
import 'package:valence_mobile/features/withdrawal/domain/repositories/withdrawal_repository.dart';

abstract final class AppDependencies {
  static final SupabaseSessionManager sessionManager = SupabaseSessionManager();
  static final ApiService apiService = ApiService(
    tokenProvider: sessionManager,
  );
  static final LocalAuthenticationService localAuthenticationService =
      LocalAuthenticationService();
  static const AppInfoService appInfoService = AppInfoService();
  static final DataRefreshCoordinator dataRefreshCoordinator =
      DataRefreshCoordinator();
  static const PdfDocumentService pdfDocumentService = PdfDocumentService();
  static final PdfShareService pdfShareService = PdfShareService();

  static final AuthRepository authRepository = AuthRepositoryImpl(
    service: AuthService(sessionManager: sessionManager),
  );
  static final AccountRepository accountRepository = ApiAccountRepository(
    dataService: AccountDataService(apiService: apiService),
  );
  static final ProfilePhotoPickerService profilePhotoPickerService =
      ProfilePhotoPickerService();
  static final CardRepository cardRepository = ApiCardRepository(
    dataService: CardDataService(apiService: apiService),
  );
  static final MovementRepository movementRepository = ApiMovementRepository(
    dataService: MovementDataService(apiService: apiService),
  );
  static final TransferRepository transferRepository = ApiTransferRepository(
    dataService: TransferDataService(apiService: apiService),
  );
  static final DepositRepository depositRepository = ApiDepositRepository(
    dataService: DepositDataService(apiService: apiService),
  );
  static final WithdrawalRepository withdrawalRepository =
      ApiWithdrawalRepository(
    dataService: WithdrawalDataService(apiService: apiService),
  );
  static final TransactionsController transactionsController =
      TransactionsController(
    getMovements: GetMovements(movementRepository),
    pdfDocumentService: pdfDocumentService,
    pdfShareService: pdfShareService,
    getMyAccount: GetMyAccount(accountRepository),
    currentSessionId: () => authRepository.currentUserId,
  );
  static const SplashDelayService splashDelayService = SplashDelayService();

  static void resetUserScopedState(String? userId) {
    transactionsController.resetForSession(userId);
    dataRefreshCoordinator.clear();
  }
}
