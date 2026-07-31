import 'package:flutter/material.dart';
import 'package:valence_mobile/app/app_dependencies.dart';
import 'package:valence_mobile/core/extensions/financial_formatting.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';
import 'package:valence_mobile/features/dashboard/domain/use_cases/get_my_card.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/quick_action_grid.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/section_header.dart';
import 'package:valence_mobile/features/dashboard/presentation/widgets/valence_dashboard_video.dart';
import 'package:valence_mobile/features/dashboard/presentation/controllers/dashboard_video_controller.dart';
import 'package:valence_mobile/features/deposit/presentation/pages/deposit_page.dart';
import 'package:valence_mobile/features/maps/presentation/pages/branches_page.dart';
import 'package:valence_mobile/features/profile/domain/models/account.dart';
import 'package:valence_mobile/features/profile/domain/use_cases/get_my_account.dart';
import 'package:valence_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';
import 'package:valence_mobile/features/transfer/presentation/pages/transfer_page.dart';
import 'package:valence_mobile/features/withdrawal/presentation/pages/withdrawal_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.controller,
    this.videoController,
    this.isVisible = true,
  });

  final DashboardController? controller;
  final DashboardVideoController? videoController;
  final bool isVisible;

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
      icon: Icons.remove_circle_outline_rounded,
      label: 'Withdraw',
      routeName: WithdrawalPage.routeName,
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
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        DashboardController(
          getMyAccount: GetMyAccount(AppDependencies.accountRepository),
          getMyCard: GetMyCard(AppDependencies.cardRepository),
        );
    if (_ownsController) {
      _controller.load();
    }
    AppDependencies.dataRefreshCoordinator.addListener(_refreshAccount);
  }

  void _refreshAccount() {
    final account = AppDependencies.dataRefreshCoordinator.account;
    if (account != null) _controller.replaceAccount(account);
  }

  @override
  void dispose() {
    AppDependencies.dataRefreshCoordinator.removeListener(_refreshAccount);
    if (_ownsController) {
      _controller.dispose();
    }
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
              _AccountSection(controller: _controller),
              AppSpacing.gapM,
              _CardSection(controller: _controller),
              AppSpacing.gapL,
              const SectionHeader(title: 'Quick Actions'),
              AppSpacing.gapM,
              const QuickActionGrid(actions: _actions),
              AppSpacing.gapL,
              const SectionHeader(title: 'Meet Your Valence Card'),
              AppSpacing.gapM,
              ValenceDashboardVideo(
                isActive: widget.isVisible,
                controller: widget.videoController,
              ),
              AppSpacing.gapXl,
            ],
          ),
        );
      },
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.isAccountLoading && controller.account == null) {
      return const _LoadingCard(label: 'Loading account information');
    }
    final error = controller.accountErrorMessage;
    if (error != null && controller.account == null) {
      return _ErrorCard(
        message: error,
        onRetry: () => controller.loadAccount(force: true),
      );
    }
    final account = controller.account;
    if (account == null) {
      return _ErrorCard(
        message: 'No account information is available.',
        onRetry: () => controller.loadAccount(force: true),
      );
    }
    return _AccountHeader(account: account);
  }
}

class _CardSection extends StatelessWidget {
  const _CardSection({required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.isCardLoading && controller.card == null) {
      return const _LoadingCard(label: 'Loading card information');
    }
    if (controller.hasNoCard) {
      return const AppCard(
        child: Row(
          children: [
            Icon(Icons.credit_card_off_rounded, color: AppColors.textTertiary),
            SizedBox(width: AppSpacing.m),
            Expanded(child: Text('No card is associated with this account.')),
          ],
        ),
      );
    }
    final error = controller.cardErrorMessage;
    if (error != null && controller.card == null) {
      return _ErrorCard(
        message: error,
        onRetry: () => controller.loadCard(force: true),
      );
    }
    final card = controller.card;
    if (card == null) return const SizedBox.shrink();
    return _CardSummary(
      card: card,
      cardholderName: controller.account?.name,
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        height: 104,
        child: Center(
          child: Semantics(
            label: label,
            child: const CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primaryLighter,
                  backgroundImage: account.profilePhotoUrl == null
                      ? null
                      : NetworkImage(account.profilePhotoUrl!),
                  child: account.profilePhotoUrl == null
                      ? Text(
                          account.name.initials,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        )
                      : null,
                ),
                AppSpacing.gapM,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome back', style: AppTextStyles.bodySmall),
                      Text(
                        account.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.gapL,
            Text('Available balance', style: AppTextStyles.labelMedium),
            AppSpacing.gapXs,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                account.balance.toCurrency(),
                maxLines: 1,
                style: AppTextStyles.displayMedium,
              ),
            ),
            AppSpacing.gapM,
            Text('Account CLABE', style: AppTextStyles.labelMedium),
            AppSpacing.gapXs,
            SelectableText(account.clabe, style: AppTextStyles.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _CardSummary extends StatelessWidget {
  const _CardSummary({
    required this.card,
    required this.cardholderName,
  });

  final BankCard card;
  final String? cardholderName;

  @override
  Widget build(BuildContext context) {
    final expiryDate = card.expiryDate;
    return Container(
      key: const Key('dashboard-bank-card'),
      width: double.infinity,
      height: 190,
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.radiusL,
        boxShadow: AppShadows.card,
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'VALENCE',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                Icon(Icons.contactless_rounded, color: AppColors.white),
              ],
            ),
            const Text(
              'DIGITAL CARD',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                card.cardNumber.maskedCardNumber,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
            ),
            AppSpacing.gapM,
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (cardholderName != null && cardholderName!.trim().isNotEmpty)
                  Expanded(
                    child: _CardField(
                      label: 'CARDHOLDER',
                      value: cardholderName!,
                    ),
                  ),
                if (expiryDate != null) ...[
                  AppSpacing.gapM,
                  _CardField(label: 'EXPIRES', value: expiryDate),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardField extends StatelessWidget {
  const _CardField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9, letterSpacing: 1),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AppCard(
        child: Column(
          children: [
            Text(message, style: AppTextStyles.bodyMedium),
            AppSpacing.gapM,
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
