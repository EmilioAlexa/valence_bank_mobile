import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/dashboard/domain/use_cases/get_my_card.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/quick_action_grid.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/section_header.dart';
import 'package:valence_mobile/features/deposit/presentation/pages/deposit_page.dart';
import 'package:valence_mobile/features/maps/presentation/pages/branches_page.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';
import 'package:valence_mobile/features/transfer/presentation/pages/transfer_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const _actions = [
    (
      icon: Icons.swap_horiz_rounded,
      label: 'Transfer',
      routeName: TransferPage.routeName,
    ),
    (
      icon: Icons.add_card_rounded,
      label: 'Deposit',
      routeName: DepositPage.routeName,
    ),
    (
      icon: Icons.receipt_long_rounded,
      label: 'Transactions',
      routeName: TransactionsPage.routeName,
    ),
    (
      icon: Icons.location_on_rounded,
      label: 'Branches',
      routeName: BranchesPage.routeName,
    ),
    (
      icon: Icons.person_rounded,
      label: 'Profile',
      routeName: ProfilePage.routeName,
    ),
  ];

  late final DashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DashboardController(
      getMyAccount: GetMyAccount(AppDependencies.accountRepository),
      getMyCard: GetMyCard(AppDependencies.cardRepository),
    )..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return ResponsivePage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ValenceAppBar(title: 'Home', showBackButton: false),
              AppSpacing.gapM,
              if (_controller.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_controller.errorMessage != null)
                _ErrorCard(
                  message: _controller.errorMessage!,
                  onRetry: () => _controller.load(force: true),
                )
              else if (_controller.account != null && _controller.card != null)
                _AccountSummary(
                  name: _controller.account!.name,
                  balance: _controller.account!.balance,
                  clabe: _controller.account!.clabe,
                  cardNumber: _controller.card!.cardNumber,
                  expiryDate: _controller.card!.expiryDate,
                ),
              AppSpacing.gapL,
              const SectionHeader(title: 'Quick Actions'),
              AppSpacing.gapM,
              const QuickActionGrid(actions: _actions),
              AppSpacing.gapXl,
            ],
          ),
        );
      },
    );
  }
}

class _AccountSummary extends StatelessWidget {
  const _AccountSummary({
    required this.name,
    required this.balance,
    required this.clabe,
    required this.cardNumber,
    required this.expiryDate,
  });

  final String name;
  final double balance;
  final String clabe;
  final String cardNumber;
  final String expiryDate;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppTextStyles.titleMedium),
          AppSpacing.gapS,
          Text(
            '\$${balance.toStringAsFixed(2)}',
            style: AppTextStyles.headlineLarge,
          ),
          AppSpacing.gapM,
          Text('CLABE: $clabe', style: AppTextStyles.bodyMedium),
          AppSpacing.gapS,
          Text(
            'Card: $cardNumber · Expires $expiryDate',
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Text(message, style: AppTextStyles.bodyMedium),
          AppSpacing.gapM,
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
