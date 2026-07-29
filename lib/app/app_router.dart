import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/features/authentication/presentation/pages/login_page.dart';
import 'package:valence_mobile/features/deposit/presentation/pages/deposit_page.dart';
import 'package:valence_mobile/features/maps/presentation/pages/branches_page.dart';
import 'package:valence_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:valence_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';
import 'package:valence_mobile/features/transfer/presentation/pages/transfer_page.dart';
import 'package:valence_mobile/features/withdrawal/presentation/pages/withdrawal_page.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (settings.name == LoginPage.routeName) {
      return _route(settings, const LoginPage());
    }

    final privatePage = switch (settings.name) {
      BranchesPage.routeName => const BranchesPage(showAppBar: true),
      DepositPage.routeName => const DepositPage(),
      ProfilePage.routeName => const ProfilePage(showAppBar: true),
      SettingsPage.routeName => const SettingsPage(),
      TransactionsPage.routeName => const TransactionsPage(),
      TransferPage.routeName => const TransferPage(),
      WithdrawalPage.routeName => const WithdrawalPage(),
      _ => null,
    };

    if (privatePage == null) {
      return _route(settings, const LoginPage());
    }
    if (!AppDependencies.authRepository.isAuthenticated) {
      return _route(settings, const LoginPage());
    }
    return _route(settings, privatePage);
  }

  static MaterialPageRoute<dynamic> _route(
    RouteSettings settings,
    Widget page,
  ) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (_) => page,
    );
  }
}
