import 'package:valence_mobile/core/services/api_service.dart';
import 'package:valence_mobile/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:valence_mobile/features/authentication/data/services/auth_service.dart';
import 'package:valence_mobile/features/authentication/data/services/supabase_session_manager.dart';
import 'package:valence_mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:valence_mobile/features/dashboard/data/repositories/api_card_repository.dart';
import 'package:valence_mobile/features/dashboard/domain/repositories/card_repository.dart';
import 'package:valence_mobile/features/profile/data/repositories/api_account_repository.dart';
import 'package:valence_mobile/features/profile/domain/repositories/account_repository.dart';
import 'package:valence_mobile/features/splash/data/services/splash_delay_service.dart';
import 'package:valence_mobile/features/transactions/data/repositories/api_movement_repository.dart';
import 'package:valence_mobile/features/transactions/domain/repositories/movement_repository.dart';
import 'package:valence_mobile/features/transfer/data/repositories/api_transfer_repository.dart';
import 'package:valence_mobile/features/transfer/domain/repositories/transfer_repository.dart';

abstract final class AppDependencies {
  static final SupabaseSessionManager sessionManager =
      SupabaseSessionManager();
  static final ApiService apiService = ApiService(
    tokenProvider: sessionManager,
  );

  static final AuthRepository authRepository = AuthRepositoryImpl(
    service: AuthService(sessionManager: sessionManager),
  );
  static final AccountRepository accountRepository =
      ApiAccountRepository(apiService: apiService);
  static final CardRepository cardRepository =
      ApiCardRepository(apiService: apiService);
  static final MovementRepository movementRepository =
      ApiMovementRepository(apiService: apiService);
  static final TransferRepository transferRepository =
      ApiTransferRepository(apiService: apiService);
  static const SplashDelayService splashDelayService = SplashDelayService();
}
